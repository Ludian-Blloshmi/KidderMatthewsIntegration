namespace DefaultPublisher.KidderMatthewsIntegration;

using Microsoft.Sales.Document;
using Microsoft.Sales.Customer;

/// <summary>
/// Business logic and validation for Kidder Matthews integration
/// Handles duplicate prevention, validation, and error logging
/// </summary>
codeunit 87200 "TMC_Integration Management"
{
    var
        CustomerNoRequiredErr: Label 'Customer No. is required for invoice creation.';
        CustomerNotFoundErr: Label 'Customer %1 does not exist in Business Central. Please create the customer first.', Comment = '%1 = Customer No.';
        SQLJobNoRequiredErr: Label 'SQL Job No. is required for integration tracking.';
        CreditMemoApplyToRequiredErr: Label 'Credit Memo must reference an Original Invoice No. in Applies-to Doc. No. field.';
        SuccessMsg: Label '%1 %2 created successfully', Comment = '%1 = Document Type, %2 = Document No.';
        InvalidCompanyFieldErr: Label 'Invalid Company Field value. Must be 1 or 2.';

    /// <summary>
    /// Validates if an invoice with the given SQL Job No already exists
    /// Returns true if duplicate found (should prevent creation)
    /// </summary>
    procedure CheckForDuplicateInvoice(SQLJobNo: Text[50]; var ExistingDocNo: Code[20]): Boolean
    var
        SalesHeader: Record "Sales Header";
    begin
        if SQLJobNo = '' then
            exit(false);

        SalesHeader.SetRange("TMC_SQL Job No", SQLJobNo);
        SalesHeader.SetFilter("Document Type", '%1|%2', SalesHeader."Document Type"::Invoice, SalesHeader."Document Type"::"Credit Memo");

        if SalesHeader.FindFirst() then begin
            ExistingDocNo := SalesHeader."No.";
            // LogDuplicateAttempt(SQLJobNo, ExistingDocNo);
            exit(true);
        end;

        exit(false);
    end;

    /// <summary>
    /// Validates required fields for invoice creation
    /// Throws error if validation fails
    /// </summary>
    procedure ValidateInvoiceData(var SalesHeader: Record "Sales Header")
    begin
        if SalesHeader."Sell-to Customer No." = '' then
            Error(CustomerNoRequiredErr);

        if not CustomerExists(SalesHeader."Sell-to Customer No.") then
            Error(CustomerNotFoundErr, SalesHeader."Sell-to Customer No.");

        if SalesHeader."TMC_SQL Job No" = '' then
            Error(SQLJobNoRequiredErr);
    end;

    /// <summary>
    /// Validates that customer exists in BC
    /// </summary>
    local procedure CustomerExists(CustomerNo: Code[20]): Boolean
    var
        Customer: Record Customer;
    begin
        exit(Customer.Get(CustomerNo));
    end;

    /// <summary>
    /// Sets up Bill-To address from alternative address data
    /// </summary>
    procedure SetAlternativeBillToAddress(var SalesHeader: Record "Sales Header"; BillToName: Text[100]; BillToAddress: Text[100]; BillToAddress2: Text[50]; BillToCity: Text[30]; BillToState: Text[30]; BillToPostCode: Code[20])
    begin
        if BillToName <> '' then begin
            SalesHeader.Validate("Bill-to Name", BillToName);
            SalesHeader."Bill-to Address" := BillToAddress;
            SalesHeader."Bill-to Address 2" := BillToAddress2;
            SalesHeader."Bill-to City" := BillToCity;
            SalesHeader."Bill-to County" := BillToState;
            SalesHeader."Bill-to Post Code" := BillToPostCode;
        end;
    end;

    /// <summary>
    /// Log integration errors for troubleshooting
    /// </summary>
    procedure LogIntegrationError(ErrorMessage: Text; SQLJobNo: Text[50]; AdditionalInfo: Text)
    begin
        // TODO: Implement proper error logging mechanism
        // CustomDimensions: SQLJobNo, ErrorMessage, AdditionalInfo
    end;

    // local procedure LogDuplicateAttempt(SQLJobNo: Text[50]; ExistingDocNo: Code[20])
    // begin
    //     // TODO: Implement proper telemetry logging
    //     // CustomDimensions: SQLJobNo, ExistingDocNo, Message: 'Duplicate invoice creation prevented'
    // end;

    /// <summary>
    /// Validates credit memo specific requirements
    /// </summary>
    procedure ValidateCreditMemo(var SalesHeader: Record "Sales Header")
    begin
        ValidateInvoiceData(SalesHeader);

        if SalesHeader."Applies-to Doc. No." = '' then
            Error(CreditMemoApplyToRequiredErr);
    end;

    /// <summary>
    /// Gets formatted response message for API calls
    /// </summary>
    procedure GetSuccessMessage(DocumentNo: Code[20]; DocumentType: Text): Text
    begin
        exit(StrSubstNo(SuccessMsg, DocumentType, DocumentNo));
    end;

    /// <summary>
    /// Validates company routing based on Company Field from SQL
    /// Note: Implementation depends on multi-company setup details
    /// </summary>
    procedure ValidateCompanyRouting(CompanyField: Integer): Boolean
    begin
        // TODO: Implement company routing validation based on client's multi-company setup
        // This should validate that transactions route to Company 1 or Company 2 as specified
        if CompanyField in [1, 2] then
            exit(true);

        Error(InvalidCompanyFieldErr);
    end;
}