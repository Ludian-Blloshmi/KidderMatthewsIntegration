# Kidder Matthews Integration - Missing Information & Clarifications Needed

## 📋 Status Update (December 29, 2025)

### ✅ What's Been Implemented:
- Core staging table and API structure
- Appraiser fields (1-5) on Sales Header and posted documents
- Write-back mechanism (BC Document No. → SQL via API)
- Payment status API endpoint (isPaid calculation)
- Invoice line staging table and creation logic
- Duplicate prevention (by SQL Job No.)
- Credit memo support with Applies-to logic
- Page extensions for viewing appraisers on invoices

### ❌ Still Blocking Power Automate Development:
1. SQL database schema details (table/column names)
2. Invoice line creation business logic clarification
3. Company routing implementation

See [IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md) for full details of what's been built.

---

## Critical Missing Information

### 1. **SQL Database Schema Details**
**Status:** ❌ MISSING - Cannot complete Power Automate without this

**Need to know:**
- Exact table name(s) in Azure SQL that contain appraisal data
- Complete list of column names in SQL (currently we have general field names but not actual SQL column names)
- Data types for each field
- Which field indicates "Ready to Invoice" status (exact column name and value to check)
- Which field will store "BC Invoiced" / "Invoiced" flag after processing
- Which fields will store write-back data:
  - BC Invoice Number (column name)
  - Invoice Date (column name)
  - Posting Date (column name, if different)

**Example needed:**
```sql
SELECT 
    [JobNo],
    [InvoiceNo],
    [ClientNo],
    [Appraiser1],
    [Appraiser2],
    ...
    [ReadyToInvoice],  -- What's the actual field name?
    [BCInvoiced]       -- What's the actual field name?
FROM [dbo].[TableName]  -- What's the actual table name?
WHERE [ReadyToInvoice] = ?  -- What value? (1, 'Y', 'True', etc.)
```

**BC Implementation Status:** ✅ APIs are ready to receive this data

---

### 2. **Invoice Line Creation Logic**
**Status:** ⚠️ PARTIALLY IMPLEMENTED - Need clarification on business logic

**What's Implemented in BC:**
- ✅ Staging line table (Tab87201 "KM Appraisal Staging Line")
- ✅ API endpoint to receive line data (Pag87207 "KM Appraisal Staging Line API")
- ✅ CreateInvoiceLines procedure that creates BC invoice lines from staging lines

**Need to know:**
- What creates the invoice LINES (not just the header)?
- Does SQL provide:
  - Description for each line?
  - Amount for each line?
  - G/L Account number for each line?
  - Quantity?
  - Unit Price?
  
- OR is there a mapping table that says:
  - "If Job Type = X, create line with G/L Account = Y"?
  
- The requirement mentions "GL mapping rules" but doesn't explain what they are

**Current gap:**
Our APIs can create invoice HEADERS with appraisers and customer info, but we need to know:
1. How many lines per invoice?
2. What determines the line content?
3. Is there a separate SQL table for invoice lines?

---

### 3. **Invoice Layout Selection**
**Status:** ⚠️ UNCLEAR

The requirement states:
> "Support five distinct invoice layouts, selected by job type"

**Need to know:**
- What are the 5 job types?
- How is job type indicated in SQL data?
- What are the 5 different layouts?
- Are these BC report layouts, or just different field groupings?
- Do different layouts require different invoice lines/GL accounts?

---

### 4. **Multi-Company Routing**
**Status:** ⚠️ PARTIALLY DEFINED

The requirement mentions:
> "Company Field (1 or 2) - Will determine which company the transaction goes to"

**Need to know:**
- What are the actual company names in BC? (e.g., "Kidder Matthews Company 1", "Kidder Matthews Company 2")
- How should Power Automate handle routing to different companies?
- Are there two separate BC environments, or one environment with two companies?
- Do both companies share the same customer master data?
- Should the API endpoint be different per company, or should we route internally?

**Current implementation:**
- We have a validation function but it doesn't actually ROUTE to companies yet

---

### 5. **Alternative Bill-To Address**
**Status:** ⚠️ NEEDS CLARIFICATION

**Need to know:**
- How is alternative address provided in SQL?
- Is it a single field with formatted address, or separate fields for:
  - Name
  - Address Line 1
  - Address Line 2
  - City
  - State
  - Zip
  - Country
- When should alternative address be used vs standard customer bill-to?
- Should this create a new Bill-to Customer record, or just override fields on the invoice?

---

### 6. **Prepayment / Retainer Handling**
**Status:** ⚠️ NEEDS DETAIL

The requirement states:
> "Retainer Received → Prepayment Amount"

**Need to know:**
- Should BC create a prepayment invoice automatically?
- Or is this just informational (show prepayment amount on final invoice)?
- If retainer was received in SQL/Access, has it already been processed in BC?
- Should the integration:
  - Create prepayment invoice first, then final invoice?
  - OR just note that prepayment was received externally?

**Current implementation:**
- API has prepayment amount field, but no business logic

---

### 7. **Posting vs Draft Invoices**
**Status:** ⚠️ CRITICAL DECISION NEEDED

**Need to know:**
- Should invoices be automatically POSTED by Power Automate, or left as DRAFTS?
- If auto-posted:
  - What if there are validation errors during posting?
  - How should exceptions be handled?
- If drafts:
  - Who posts them and when?
  - Should SQL be updated when created, or only when posted?
  - Do we need a second API call to mark as posted?

**Recommendation:**
Best practice is to create as DRAFT, allow accounting to review, then post manually or via batch. But this needs client confirmation.

---

### 8. **Payment Status Detection Logic**
**Status:** ⚠️ NEEDS DETAIL

The requirement states:
> "A Paid indicator/status will flow back to Access/SQL"

**Need to know:**
- How often should payment status be checked? (Daily? Real-time? On-demand?)
- Should it only check fully paid invoices, or partial payments too?
- Definition of "Paid":
  - Remaining Amount = 0?
  - Invoice Closed?
  - Applied entries exist?
- Should credit memos affect paid status?

**Current implementation:**
- API checks `Closed` field and `Remaining Amount = 0`
- But no automated schedule for calling this API back to SQL

---

### 9. **Customer Master Data Synchronization**
**Status:** ⚠️ PROCESS QUESTION

**Need to know:**
- How are customers created in BC?
- If SQL has a customer that doesn't exist in BC:
  - Should integration auto-create customer?
  - Or should it error and require manual creation?
- What's the master source for customer data?
- Should customer information be synced back to SQL?

**Current implementation:**
- Validation checks if customer exists
- Errors if customer not found
- Does NOT auto-create customers

---

### 10. **Exception Handling & Logging**
**Status:** ⚠️ NEEDS DETAIL

**Need to know:**
- Where should error logs be stored?
  - BC telemetry only?
  - SQL table?
  - Email notifications?
  - Power Automate run history?
- Who monitors errors?
- What's the retry logic?
- How are failed records reprocessed?

**Current implementation:**
- Basic telemetry logging in BC
- No email notifications
- No SQL error table

---

### 11. **Authentication & Security**
**Status:** ⚠️ TECHNICAL SETUP

**Need to know:**
- How will Power Automate authenticate to BC?
  - OAuth 2.0 with Azure AD app registration (recommended)?
  - Basic Auth (being deprecated)?
  - Service-to-Service?
- Which BC user account will be used for API calls?
- What permissions are needed?
- Is AAD app already registered, or needs to be created?

---

### 12. **Testing Environment**
**Status:** ❓ UNKNOWN

**Need to know:**
- Is there a BC Sandbox environment for testing?
- Is there a test/dev SQL database?
- What's the process for testing before go-live?
- Who performs UAT (User Acceptance Testing)?

---

## Minor Clarifications Needed

### 13. **Use Code Field**
The mapping table states:
> "Use Code → Not Needed"

**Clarification:** Confirm this field can be ignored completely.

---

### 14. **Invoice Numbering**
**Need to know:**
- Should we use the standard BC number series for invoices?
- Or create a custom number series for appraisal invoices? (e.g., "APR-INV-001")
- Should number series be different per company?

---

### 15. **Tax/VAT Handling**
**Status:** ❓ NOT MENTIONED

**Need to know:**
- Are these invoices subject to sales tax?
- If yes, how is tax determined?
  - Customer tax area?
  - G/L account default?
  - Provided from SQL?
- What tax setup exists in BC?

---

### 16. **Credit Memo Specific Details**
**Need to know:**
- Can credit memos have partial amounts, or always full invoice reversal?
- Should credit memo lines be copied from original invoice?
- Or does SQL provide different lines for credit memo?

---

### 17. **Manual Trigger Setup**
The requirement states:
> "Option for manual kickoff for Accounting team"

**Need to know:**
- Should this be a button in BC?
- Or just the manual "Run" button in Power Automate?
- Who has access to trigger manually?

---

## Recommended Next Steps

### Phase 1: Data Discovery (IMMEDIATE)
1. ✅ Get complete SQL schema export
2. ✅ Get sample data from SQL (5-10 test records)
3. ✅ Clarify invoice line creation logic
4. ✅ Define the 5 invoice layouts

### Phase 2: Technical Setup (WEEK 1)
1. Set up Azure AD app registration for API authentication
2. Configure BC API permissions
3. Set up BC sandbox for testing
4. Create test SQL database/table

### Phase 3: Development (WEEK 2-3)
1. Complete Power Automate flow based on SQL schema
2. Build invoice line creation logic based on GL mapping
3. Implement company routing
4. Build error handling and logging

### Phase 4: Testing (WEEK 4)
1. Execute all acceptance tests
2. UAT with accounting team
3. Performance testing
4. Error scenario testing

---

## What We've Built So Far

### ✅ Completed Components

1. **Table Extension** - Sales Header with 5 appraiser fields + SQL Job No
2. **API Pages**:
   - Sales Invoice API (create/read invoices)
   - Sales Credit Memo API (create credit memos with applies-to)
   - Invoice Payment Status API (check paid status)
3. **Business Logic Codeunit** - Validation, duplicate prevention, error logging
4. **Page Extensions** - Show appraiser fields on Invoice and Credit Memo pages
5. **Posted Document Extensions** - Preserve appraiser data after posting
6. **Event Subscriber** - Transfer appraiser fields during posting

### ⏳ Cannot Complete Without Answers

1. **Power Automate Flow** - Needs SQL schema, connection strings, exact field mappings
2. **Invoice Line Logic** - Needs GL mapping rules
3. **Company Routing** - Needs company names and routing logic
4. **Auto-posting** - Needs decision on draft vs posted
5. **Payment Status Sync** - Needs schedule and SQL write-back details

---

## Questions to Ask Kidder Matthews

### Email Template

**Subject:** Kidder Matthews Integration - Information Needed to Complete Development

Hi Team,

We've completed the Business Central AL extension foundation for the appraisal invoicing integration. To proceed with the Power Automate flow and complete the solution, we need the following information:

**CRITICAL (Cannot proceed without):**
1. SQL database schema - Please provide:
   - Connection string or database name
   - Table name(s) for appraisal data
   - Complete list of column names and data types
   - Sample export of 5-10 test records

2. Invoice line creation logic - How do we determine:
   - What line items to add to each invoice?
   - G/L accounts, descriptions, amounts?
   - Is there a mapping table or business rules document?

3. The "5 distinct invoice layouts" mentioned - Please describe each layout and how job type determines which layout to use.

**IMPORTANT (Needed before go-live):**
4. Multi-company setup - Actual company names in BC and routing rules
5. Alternative bill-to address - SQL field names and usage rules
6. Posting preference - Should invoices be auto-posted or left as drafts?
7. Prepayment handling - Should BC create prepayment invoices or just track amounts?
8. Payment status sync - How often and what triggers the check?

**NICE TO HAVE (Can work around if needed):**
9. Customer creation process - Auto-create or require pre-setup?
10. Error notification preferences - Email, logging location, retry logic
11. Authentication details - Azure AD app info for API access
12. Testing environment access

Please let me know if you'd like to schedule a call to discuss these items.

Best regards,
[Your Name]

---

**Document Generated:** December 24, 2025  
**BC Extension Version:** 1.0.0.0  
**ID Range:** 87200-87249
