namespace DefaultPublisher.KidderMatthewsIntegration;

using Microsoft.Sales.History;
using Microsoft.Sales.Receivables;

/// <summary>
/// Custom API page to expose payment status for posted sales invoices
/// Used by Power Automate to check if invoices are paid and update Azure SQL
/// </summary>
page 87202 "TMC_Invoice Payment Status API"
{
    APIGroup = 'kidderMatthews';
    APIPublisher = 'tmc';
    APIVersion = 'v1.0';
    Caption = 'TMC_Invoice Payment Status';
    EntityName = 'invoicePaymentStatus';
    EntitySetName = 'invoicePaymentStatuses';
    PageType = API;
    SourceTable = "Sales Invoice Header";
    DelayedInsert = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ODataKeyFields = SystemId;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                }
                field(number; Rec."No.")
                {
                    Caption = 'Invoice No.';
                }
                field(sqlJobNo; Rec."TMC_SQL Job No")
                {
                    Caption = 'SQL Job No.';
                }
                field(customerNumber; Rec."Sell-to Customer No.")
                {
                    Caption = 'Customer No.';
                }
                field(externalDocumentNumber; Rec."External Document No.")
                {
                    Caption = 'External Document No.';
                }
                field(postingDate; Rec."Posting Date")
                {
                    Caption = 'Posting Date';
                }
                field(dueDate; Rec."Due Date")
                {
                    Caption = 'Due Date';
                }
                field(amount; Rec.Amount)
                {
                    Caption = 'Amount';
                }
                field(amountIncludingVAT; Rec."Amount Including VAT")
                {
                    Caption = 'Amount Including VAT';
                }
                field(remainingAmount; Rec."Remaining Amount")
                {
                    Caption = 'Remaining Amount';
                }
                field(closed; Rec.Closed)
                {
                    Caption = 'Closed';
                    ToolTip = 'Indicates if the invoice is fully paid and closed';
                }
                field(isPaid; IsPaid)
                {
                    Caption = 'Is Paid';
                    ToolTip = 'Calculated field - true if Remaining Amount is 0 or Closed is true';
                }
                field(lastModifiedDateTime; Rec.SystemModifiedAt)
                {
                    Caption = 'Last Modified Date Time';
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CalculatePaymentStatus();
    end;

    local procedure CalculatePaymentStatus()
    begin
        // Invoice is considered paid if closed or remaining amount is zero
        IsPaid := Rec.Closed or (Rec."Remaining Amount" = 0);
    end;

    var
        IsPaid: Boolean;
}