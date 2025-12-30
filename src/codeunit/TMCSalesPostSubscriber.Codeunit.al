namespace DefaultPublisher.KidderMatthewsIntegration;

using Microsoft.Sales.Document;
using Microsoft.Sales.Posting;
using Microsoft.Sales.History;

/// <summary>
/// Subscribes to sales posting events to transfer appraiser fields to posted documents
/// and update staging table for write-back to SQL
/// </summary>
codeunit 87201 "TMC_Sales Post Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnAfterSalesInvHeaderInsert', '', true, true)]
    local procedure OnAfterSalesInvHeaderInsert(var SalesInvHeader: Record "Sales Invoice Header"; SalesHeader: Record "Sales Header"; CommitIsSuppressed: Boolean)
    begin
        this.TransferAppraisersToPostedInvoice(SalesInvHeader, SalesHeader);
        this.UpdateStagingTableAfterPosting(SalesHeader."TMC_SQL Job No", SalesInvHeader."No.", SalesInvHeader."Posting Date");
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnAfterSalesCrMemoHeaderInsert', '', true, true)]
    local procedure OnAfterSalesCrMemoHeaderInsert(var SalesCrMemoHeader: Record "Sales Cr.Memo Header"; SalesHeader: Record "Sales Header"; CommitIsSuppressed: Boolean)
    begin
        this.TransferAppraisersToPostedCreditMemo(SalesCrMemoHeader, SalesHeader);
        this.UpdateStagingTableAfterPosting(SalesHeader."TMC_SQL Job No", SalesCrMemoHeader."No.", SalesCrMemoHeader."Posting Date");
    end;

    local procedure TransferAppraisersToPostedInvoice(var SalesInvHeader: Record "Sales Invoice Header"; SalesHeader: Record "Sales Header")
    begin
        SalesInvHeader."TMC_Appraiser 1" := SalesHeader."TMC_Appraiser 1";
        SalesInvHeader."TMC_Appraiser 2" := SalesHeader."TMC_Appraiser 2";
        SalesInvHeader."TMC_Appraiser 3" := SalesHeader."TMC_Appraiser 3";
        SalesInvHeader."TMC_Appraiser 4" := SalesHeader."TMC_Appraiser 4";
        SalesInvHeader."TMC_Appraiser 5" := SalesHeader."TMC_Appraiser 5";
        SalesInvHeader."TMC_SQL Job No" := SalesHeader."TMC_SQL Job No";
        SalesInvHeader.Modify();
    end;

    local procedure TransferAppraisersToPostedCreditMemo(var SalesCrMemoHeader: Record "Sales Cr.Memo Header"; SalesHeader: Record "Sales Header")
    begin
        SalesCrMemoHeader."TMC_Appraiser 1" := SalesHeader."TMC_Appraiser 1";
        SalesCrMemoHeader."TMC_Appraiser 2" := SalesHeader."TMC_Appraiser 2";
        SalesCrMemoHeader."TMC_Appraiser 3" := SalesHeader."TMC_Appraiser 3";
        SalesCrMemoHeader."TMC_Appraiser 4" := SalesHeader."TMC_Appraiser 4";
        SalesCrMemoHeader."TMC_Appraiser 5" := SalesHeader."TMC_Appraiser 5";
        SalesCrMemoHeader."TMC_SQL Job No" := SalesHeader."TMC_SQL Job No";
        SalesCrMemoHeader.Modify();
    end;

    /// <summary>
    /// Updates staging table with posted document information for write-back to SQL
    /// This enables Power Automate to read the posted invoice number and update Azure SQL
    /// </summary>
    local procedure UpdateStagingTableAfterPosting(SQLJobNo: Text[50]; PostedDocNo: Code[20]; PostingDate: Date)
    var
        StagingRec: Record "TMC_Appraisal Staging";
    begin
        if SQLJobNo = '' then
            exit;

        StagingRec.SetRange("Job No.", SQLJobNo);
        StagingRec.SetRange("Processing Status", StagingRec."Processing Status"::Processed);
        if StagingRec.FindFirst() then begin
            // Update with posted document information
            // Note: Power Automate will read these fields to update SQL
            StagingRec."BC Document No." := PostedDocNo;
            StagingRec."Posting Date" := PostingDate;
            StagingRec."External System Updated" := false; // Will be set to true by Power Automate after successful write-back
            StagingRec.Modify(true);
        end;
    end;
}