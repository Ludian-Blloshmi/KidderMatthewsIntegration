# Kidder Matthews Integration - Implementation Guide

## Overview
This Business Central extension provides the foundation for integrating Azure SQL appraisal data with Dynamics 365 Business Central for automated invoice creation.

## Architecture

### Components Created

#### 1. Table Extensions
- **Tab-Ext87200.SalesHeaderExt.al** - Adds appraiser fields to Sales Header
- **Tab-Ext87201.PostedSalesInvHdrExt.al** - Preserves appraiser data in posted invoices
- **Tab-Ext87202.PostedSalesCrMemoExt.al** - Preserves appraiser data in posted credit memos

#### 2. API Pages (for Power Automate)
- **Pag87200.SalesInvoiceAPI.al** - Create/read sales invoices
  - Endpoint: `/api/tmc/kidderMatthews/v1.0/salesInvoices`
- **Pag87201.SalesCreditMemoAPI.al** - Create credit memos
  - Endpoint: `/api/tmc/kidderMatthews/v1.0/salesCreditMemos`
- **Pag87202.InvoicePaymentStatusAPI.al** - Check payment status
  - Endpoint: `/api/tmc/kidderMatthews/v1.0/invoicePaymentStatuses`

#### 3. Business Logic
- **Cod87200.IntegrationManagement.al** - Validation and error handling
- **Cod87201.SalesPostSubscriber.al** - Event subscribers for posting

#### 4. UI Extensions
- **Pag-Ext87201.SalesInvoiceExt.al** - Shows appraiser fields on invoice page
- **Pag-Ext87202.SalesCreditMemoExt.al** - Shows appraiser fields on credit memo page

## Data Flow

### Invoice Creation Flow
```
Azure SQL (Ready to Invoice)
    ↓
Power Automate (Scheduled/Manual)
    ↓
BC API - Create Sales Invoice
    ↓
BC Validation (Customer exists, required fields)
    ↓
Sales Invoice Created (Draft or Posted)
    ↓
Write Back to SQL (Invoice No, Date, Status)
```

### Payment Status Flow
```
BC - Invoice Posted & Payment Applied
    ↓
Power Automate (Scheduled)
    ↓
BC API - Check Payment Status
    ↓
Update SQL (Paid Flag)
```

## API Usage Examples

### 1. Create Sales Invoice

**Endpoint:** `POST /api/tmc/kidderMatthews/v1.0/salesInvoices`

**Request Body:**
```json
{
  "customerNumber": "C00001",
  "externalDocumentNumber": "APR-2025-001",
  "documentDate": "2025-12-24",
  "postingDate": "2025-12-24",
  "billToCustomerNo": "C00001",
  "billToName": "Alternative Client Name",
  "billToAddress": "123 Main St",
  "billToCity": "Seattle",
  "billToState": "WA",
  "billToPostCode": "98101",
  "prepaymentAmount": 5000.00,
  "appraiser1": "John Smith",
  "appraiser2": "Jane Doe",
  "appraiser3": "",
  "appraiser4": "",
  "appraiser5": "",
  "sqlJobNo": "JOB-12345"
}
```

**Response:**
```json
{
  "id": "guid-here",
  "number": "INV-001234",
  "customerNumber": "C00001",
  "status": "Open",
  ...
}
```

### 2. Add Invoice Lines

**Note:** Lines must be added separately using the standard BC API or subpage part.

**Endpoint:** `POST /api/v2.0/salesInvoiceLines`

**Request Body:**
```json
{
  "documentId": "guid-from-invoice-creation",
  "lineType": "Account",
  "accountNumber": "40100",
  "description": "Appraisal Services",
  "quantity": 1,
  "unitPrice": 2500.00
}
```

### 3. Create Credit Memo

**Endpoint:** `POST /api/tmc/kidderMatthews/v1.0/salesCreditMemos`

**Request Body:**
```json
{
  "customerNumber": "C00001",
  "externalDocumentNumber": "CM-APR-2025-001",
  "appliesToDocNo": "INV-001234",
  "appliesToDocType": "Invoice",
  "documentDate": "2025-12-24",
  "postingDate": "2025-12-24",
  "appraiser1": "John Smith",
  "sqlJobNo": "JOB-12345-CM"
}
```

### 4. Check Payment Status

**Endpoint:** `GET /api/tmc/kidderMatthews/v1.0/invoicePaymentStatuses`

**Query Parameters:**
- Filter by SQL Job No: `?$filter=sqlJobNo eq 'JOB-12345'`
- Filter by Invoice No: `?$filter=number eq 'INV-001234'`
- Filter paid invoices: `?$filter=isPaid eq true`

**Response:**
```json
{
  "value": [
    {
      "id": "guid",
      "number": "INV-001234",
      "sqlJobNo": "JOB-12345",
      "customerNumber": "C00001",
      "postingDate": "2025-12-24",
      "amount": 10000.00,
      "amountIncludingVAT": 10800.00,
      "remainingAmount": 0.00,
      "closed": true,
      "isPaid": true,
      "lastModifiedDateTime": "2025-12-24T14:30:00Z"
    }
  ]
}
```

## Power Automate Flow Design

### Scheduled Flow (Invoice Creation)

**Trigger:** Recurrence (Noon and Midnight)

**Steps:**
1. **SQL Query** - Get ready to invoice records
   ```sql
   SELECT * FROM [AppraisalTable]
   WHERE ReadyToInvoice = 1 
   AND BCInvoiced = 0
   ```

2. **For Each Record**:
   - **Check Duplicate** (optional validation step)
   - **HTTP Request - Create Invoice**
     - Method: POST
     - URI: `https://{bc-environment}/api/tmc/kidderMatthews/v1.0/salesInvoices`
     - Authentication: OAuth 2.0
     - Body: Map SQL fields to JSON
   
   - **HTTP Request - Create Invoice Lines**
     - For each line item (based on GL mapping)
   
   - **Condition - Success**:
     - **SQL Update** - Write back invoice number and status
       ```sql
       UPDATE [AppraisalTable]
       SET BCInvoiceNo = @{body('Create_Invoice')?['number']},
           BCInvoiced = 1,
           InvoiceDate = @{body('Create_Invoice')?['postingDate']}
       WHERE JobNo = @{items('For_Each')?['JobNo']}
       ```
   
   - **Condition - Failure**:
     - Log error
     - Send notification email
     - Leave SQL record unchanged for retry

### Scheduled Flow (Payment Status)

**Trigger:** Recurrence (Daily at 6 AM)

**Steps:**
1. **HTTP Request - Get Payment Status**
   - Method: GET
   - URI: `https://{bc-environment}/api/tmc/kidderMatthews/v1.0/invoicePaymentStatuses`
   - Filter: Only invoices updated in last 7 days

2. **For Each Invoice**:
   - **Condition - Is Paid = True**:
     - **SQL Update**
       ```sql
       UPDATE [AppraisalTable]
       SET Paid = 1
       WHERE BCInvoiceNo = @{items('For_Each')?['number']}
       ```

### Manual Flow

Create a Power Automate button flow with same logic as scheduled flow, accessible to accounting team.

## Deployment Steps

### 1. Prepare BC Environment
```powershell
# Publish extension to BC sandbox
Publish-NAVApp -ServerInstance BC260 -Path "Kidder Matthews Integration_1.0.0.0.app"

# Install extension
Install-NAVApp -ServerInstance BC260 -Name "Kidder Matthews Integration"
```

### 2. Configure API Authentication

Create Azure AD App Registration:
1. Azure Portal → App Registrations → New Registration
2. Note Application (client) ID
3. Certificates & Secrets → New client secret
4. API Permissions → Add Dynamics 365 Business Central API
5. Grant admin consent

BC User Setup:
1. Create service user account in BC
2. Assign proper permissions (Sales Invoice posting)
3. Enable Web Services access

### 3. Test API Endpoints

Use Postman or similar tool to test each API endpoint with sample data before building Power Automate flow.

### 4. Build Power Automate Flows

Create flows based on design above, testing with small data sets first.

### 5. User Acceptance Testing

Execute all acceptance tests from requirements document.

## Maintenance

### Monitoring
- Check BC telemetry for integration errors (Event IDs: 0000KM1, 0000KM2)
- Review Power Automate run history daily
- Monitor SQL table for stuck records (ReadyToInvoice=1 but BCInvoiced=0 for >24 hours)

### Common Issues

**Issue:** Duplicate invoice creation  
**Solution:** Verify KM SQL Job No is unique and properly set

**Issue:** Customer not found error  
**Solution:** Ensure customer exists in BC before triggering integration, or enable auto-create

**Issue:** Invoice lines not created  
**Solution:** Check GL mapping rules and verify G/L accounts exist in BC

## Security Considerations

1. **API Authentication** - Use OAuth 2.0, never basic auth
2. **Least Privilege** - Service account should only have sales invoice permissions
3. **Audit Trail** - All API changes are logged in BC
4. **Data Classification** - Appraiser fields marked as CustomerContent
5. **SQL Injection** - Use parameterized queries in Power Automate

## Support Contacts

- **TMC Development Team** - For BC extension issues
- **Kidder Matthews IT** - For SQL database access
- **Power Automate Support** - For flow design and troubleshooting

## Version History

- **v1.0.0.0** - Initial release (December 24, 2025)
  - Appraiser fields on Sales Invoice/Credit Memo
  - API pages for integration
  - Payment status tracking
  - Duplicate prevention logic

## Next Steps

See [MISSING_INFORMATION.md](MISSING_INFORMATION.md) for required details to complete the integration.
