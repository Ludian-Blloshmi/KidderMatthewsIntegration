namespace DefaultPublisher.KidderMatthewsIntegration;

using Microsoft.Sales.Document;
using Microsoft.Sales.Customer;

/// <summary>
/// Manages processing of staging table records into BC sales documents
/// </summary>
codeunit 87202 "TMC_Staging Management"
{
    /// <summary>
    /// Process a single staging record
    /// </summary>
    procedure ProcessStagingRecord(var StagingRec: Record "TMC_Appraisal Staging")
    var
        IntegrationMgt: Codeunit "TMC_Integration Management";
        ExistingDocNo: Code[20];
        DuplicateInvoiceErr: Label 'Duplicate: Invoice already exists with Job No. %1 (Document No. %2)', Comment = '%1 = Job No., %2 = Document No.';
        CustomerNotExistErr: Label 'Customer %1 does not exist in Business Central', Comment = '%1 = Customer No.';
    begin
        if StagingRec."Processing Status" = StagingRec."Processing Status"::Processed then
            Error('This record has already been processed.');

        // Set status to in process
        StagingRec."Processing Status" := StagingRec."Processing Status"::"In Process";
        StagingRec.Modify(true);
        Commit();

        // Check for duplicates
        if IntegrationMgt.CheckForDuplicateInvoice(StagingRec."Job No.", ExistingDocNo) then begin
            StagingRec."Processing Status" := StagingRec."Processing Status"::Duplicate;
            StagingRec."Error Message" := StrSubstNo(DuplicateInvoiceErr, StagingRec."Job No.", ExistingDocNo);
            StagingRec."BC Document No." := ExistingDocNo;
            StagingRec.Modify(true);
            Commit();
            exit;
        end;

        // Validate customer exists
        if not StagingRec."Customer Exists" then begin
            StagingRec."Processing Status" := StagingRec."Processing Status"::Error;
            StagingRec."Error Message" := StrSubstNo(CustomerNotExistErr, StagingRec."Customer No.");
            StagingRec.Modify(true);
            Commit();
            exit;
        end;

        // Process based on document type
        case StagingRec."Document Type" of
            StagingRec."Document Type"::Invoice:
                CreateSalesInvoice(StagingRec);
            StagingRec."Document Type"::"Credit Memo":
                CreateSalesCreditMemo(StagingRec);
        end;
    end;

    /// <summary>
    /// Process all pending staging records
    /// </summary>
    procedure ProcessPendingRecords(): Integer
    var
        StagingRec: Record "TMC_Appraisal Staging";
        ProcessedCount: Integer;
    begin
        ProcessedCount := 0;
        StagingRec.SetRange("Processing Status", StagingRec."Processing Status"::Pending);
        StagingRec.SetRange("Ready to Process", true);
        StagingRec.SetFilter("Customer No.", '<>%1', '');

        if StagingRec.FindSet() then
            repeat
                if ProcessSingleRecord(StagingRec) then
                    ProcessedCount += 1;
            until StagingRec.Next() = 0;

        Message('Processed %1 records', ProcessedCount);
        exit(ProcessedCount);
    end;

    local procedure ProcessSingleRecord(var StagingRec: Record "TMC_Appraisal Staging"): Boolean
    begin
        Commit();
        if not Codeunit.Run(Codeunit::"TMC_Staging Management", StagingRec) then begin
            StagingRec.Get(StagingRec."Entry No.");
            StagingRec."Processing Status" := StagingRec."Processing Status"::Error;
            StagingRec."Error Message" := CopyStr(GetLastErrorText(), 1, 250);
            StagingRec.Modify(true);
            Commit();
            ClearLastError();
            exit(false);
        end;
        exit(true);
    end;

    local procedure CreateSalesInvoice(var StagingRec: Record "TMC_Appraisal Staging")
    var
        SalesHeader: Record "Sales Header";
    begin
        SalesHeader.Init();
        SalesHeader."Document Type" := SalesHeader."Document Type"::Invoice;
        SalesHeader.Insert(true);

        // Transfer data from staging to sales header
        TransferToSalesHeader(SalesHeader, StagingRec);

        SalesHeader.Modify(true);

        // Create invoice lines from staging lines
        CreateInvoiceLines(SalesHeader, StagingRec."Entry No.");

        // Update staging record
        StagingRec."Processing Status" := StagingRec."Processing Status"::Processed;
        StagingRec."BC Document No." := SalesHeader."No.";
        StagingRec."BC Document Type" := SalesHeader."Document Type";
        StagingRec."Processed Date Time" := CurrentDateTime;
        StagingRec."Error Message" := '';
        StagingRec.Modify(true);
    end;

    local procedure CreateSalesCreditMemo(var StagingRec: Record "TMC_Appraisal Staging")
    var
        SalesHeader: Record "Sales Header";
    begin
        SalesHeader.Init();
        SalesHeader."Document Type" := SalesHeader."Document Type"::"Credit Memo";
        SalesHeader.Insert(true);

        // Transfer data from staging to sales header
        TransferToSalesHeader(SalesHeader, StagingRec);

        // Set applies-to for credit memo
        if StagingRec."Original Invoice No." <> '' then begin
            SalesHeader.Validate("Applies-to Doc. Type", SalesHeader."Applies-to Doc. Type"::Invoice);
            SalesHeader.Validate("Applies-to Doc. No.", StagingRec."Original Invoice No.");
        end;

        SalesHeader.Modify(true);

        // Create credit memo lines from staging lines
        CreateInvoiceLines(SalesHeader, StagingRec."Entry No.");

        // Update staging record
        StagingRec."Processing Status" := StagingRec."Processing Status"::Processed;
        StagingRec."BC Document No." := SalesHeader."No.";
        StagingRec."BC Document Type" := SalesHeader."Document Type";
        StagingRec."Processed Date Time" := CurrentDateTime;
        StagingRec."Error Message" := '';
        StagingRec.Modify(true);
    end;

    local procedure TransferToSalesHeader(var SalesHeader: Record "Sales Header"; StagingRec: Record "TMC_Appraisal Staging")
    begin
        // Customer information
        SalesHeader.Validate("Sell-to Customer No.", StagingRec."Customer No.");

        // External document number - truncate to avoid overflow
        if StagingRec."Client No." <> '' then
            SalesHeader."External Document No." := CopyStr(StagingRec."Client No.", 1, MaxStrLen(SalesHeader."External Document No."));

        // Dates
        if StagingRec."Document Date" <> 0D then
            SalesHeader.Validate("Document Date", StagingRec."Document Date");
        if StagingRec."Posting Date" <> 0D then
            SalesHeader.Validate("Posting Date", StagingRec."Posting Date");

        // Alternative Bill-To Address
        if StagingRec."Bill-to Name" <> '' then begin
            SalesHeader."Bill-to Name" := StagingRec."Bill-to Name";
            SalesHeader."Bill-to Address" := StagingRec."Bill-to Address";
            SalesHeader."Bill-to Address 2" := StagingRec."Bill-to Address 2";
            SalesHeader."Bill-to City" := StagingRec."Bill-to City";
            SalesHeader."Bill-to County" := StagingRec."Bill-to State";
            SalesHeader."Bill-to Post Code" := StagingRec."Bill-to Post Code";
        end;

        // Note: Prepayment Amount field doesn't exist on Sales Header - use Prepayment % instead if needed
        // if StagingRec."Retainer Received" <> 0 then
        //     SalesHeader."Prepayment %" := CalculatePrepaymentPercent(StagingRec."Retainer Received");

        // Appraiser fields
        SalesHeader."TMC_Appraiser 1" := StagingRec."Appraiser 1";
        SalesHeader."TMC_Appraiser 2" := StagingRec."Appraiser 2";
        SalesHeader."TMC_Appraiser 3" := StagingRec."Appraiser 3";
        SalesHeader."TMC_Appraiser 4" := StagingRec."Appraiser 4";
        SalesHeader."TMC_Appraiser 5" := StagingRec."Appraiser 5";

        // SQL Job No for tracking
        SalesHeader."TMC_SQL Job No" := StagingRec."Job No.";
    end;

    /// <summary>
    /// Creates invoice/credit memo lines from staging line records
    /// </summary>
    local procedure CreateInvoiceLines(var SalesHeader: Record "Sales Header"; StagingEntryNo: Integer)
    var
        StagingLine: Record "TMC_Appraisal Staging Line";
        SalesLine: Record "Sales Line";
        LineNo: Integer;
    begin
        LineNo := 10000;

        StagingLine.SetRange("Entry No.", StagingEntryNo);
        if StagingLine.FindSet() then
            repeat
                SalesLine.Init();
                SalesLine."Document Type" := SalesHeader."Document Type";
                SalesLine."Document No." := SalesHeader."No.";
                SalesLine."Line No." := LineNo;
                SalesLine.Insert(true);

                // Transfer line data
                if StagingLine."Type" <> StagingLine."Type"::" " then
                    SalesLine.Validate("Type", StagingLine."Type");

                if StagingLine."No." <> '' then
                    SalesLine.Validate("No.", StagingLine."No.");

                if StagingLine.Description <> '' then
                    SalesLine.Description := StagingLine.Description;

                if StagingLine."Description 2" <> '' then
                    SalesLine."Description 2" := StagingLine."Description 2";

                if StagingLine.Quantity <> 0 then
                    SalesLine.Validate(Quantity, StagingLine.Quantity);

                if StagingLine."Unit Price" <> 0 then
                    SalesLine.Validate("Unit Price", StagingLine."Unit Price");

                if StagingLine."Line Amount" <> 0 then
                    SalesLine.Validate("Line Amount", StagingLine."Line Amount");

                if StagingLine."Line Discount %" <> 0 then
                    SalesLine.Validate("Line Discount %", StagingLine."Line Discount %");

                SalesLine.Modify(true);
                LineNo += 10000;
            until StagingLine.Next() = 0;
    end;
}