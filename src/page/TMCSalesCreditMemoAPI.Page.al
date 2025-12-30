namespace DefaultPublisher.KidderMatthewsIntegration;

using Microsoft.Sales.Document;
using Microsoft.Integration.Graph;

/// <summary>
/// Custom API page for creating Sales Credit Memos from Azure SQL via Power Automate
/// Supports credit memo creation with Applies-to Doc reference
/// </summary>
page 87201 "TMC_Sales Credit Memo API"
{
    APIGroup = 'kidderMatthews';
    APIPublisher = 'tmc';
    APIVersion = 'v1.0';
    Caption = 'TMC_Sales Credit Memo';
    DelayedInsert = true;
    EntityName = 'salesCreditMemo';
    EntitySetName = 'salesCreditMemos';
    PageType = API;
    SourceTable = "Sales Header";
    SourceTableView = where("Document Type" = const("Credit Memo"));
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
                    Editable = false;
                }
                field(number; Rec."No.")
                {
                    Caption = 'No.';
                    Editable = false;
                }
                field(customerNumber; Rec."Sell-to Customer No.")
                {
                    Caption = 'Customer No.';
                }
                field(customerName; Rec."Sell-to Customer Name")
                {
                    Caption = 'Customer Name';
                    Editable = false;
                }
                field(externalDocumentNumber; Rec."External Document No.")
                {
                    Caption = 'External Document No.';
                }
                field(appliesToDocNo; Rec."Applies-to Doc. No.")
                {
                    Caption = 'Applies-to Doc. No.';
                    ToolTip = 'Original Invoice Number that this credit memo applies to';
                }
                field(appliesToDocType; Rec."Applies-to Doc. Type")
                {
                    Caption = 'Applies-to Doc. Type';
                }
                field(documentDate; Rec."Document Date")
                {
                    Caption = 'Document Date';
                }
                field(postingDate; Rec."Posting Date")
                {
                    Caption = 'Posting Date';
                }
                // Bill-to fields
                field(billToCustomerNo; Rec."Bill-to Customer No.")
                {
                    Caption = 'Bill-to Customer No.';
                }
                field(billToName; Rec."Bill-to Name")
                {
                    Caption = 'Bill-to Name';
                }
                field(billToAddress; Rec."Bill-to Address")
                {
                    Caption = 'Bill-to Address';
                }
                field(billToAddress2; Rec."Bill-to Address 2")
                {
                    Caption = 'Bill-to Address 2';
                }
                field(billToCity; Rec."Bill-to City")
                {
                    Caption = 'Bill-to City';
                }
                field(billToState; Rec."Bill-to County")
                {
                    Caption = 'Bill-to State';
                }
                field(billToPostCode; Rec."Bill-to Post Code")
                {
                    Caption = 'Bill-to Post Code';
                }
                // Custom Appraiser fields
                field(appraiser1; Rec."TMC_Appraiser 1")
                {
                    Caption = 'Appraiser 1';
                }
                field(appraiser2; Rec."TMC_Appraiser 2")
                {
                    Caption = 'Appraiser 2';
                }
                field(appraiser3; Rec."TMC_Appraiser 3")
                {
                    Caption = 'Appraiser 3';
                }
                field(appraiser4; Rec."TMC_Appraiser 4")
                {
                    Caption = 'Appraiser 4';
                }
                field(appraiser5; Rec."TMC_Appraiser 5")
                {
                    Caption = 'Appraiser 5';
                }
                field(sqlJobNo; Rec."TMC_SQL Job No")
                {
                    Caption = 'SQL Job No.';
                }
                // Status fields
                field(status; Rec.Status)
                {
                    Caption = 'Status';
                    Editable = false;
                }
                field(lastModifiedDateTime; Rec.SystemModifiedAt)
                {
                    Caption = 'Last Modified Date Time';
                    Editable = false;
                }
            }
            // Note: SubPageLink with Document Id doesn't work - requires API v2.0 or custom implementation
            // part(salesCreditMemoLines; "Sales Cr. Memo Line Entity")
            // {
            //     Caption = 'Lines';
            //     EntityName = 'salesCreditMemoLine';
            //     EntitySetName = 'salesCreditMemoLines';
            //     SubPageLink = "Document Id" = field(SystemId);
            // }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Rec."Document Type" := Rec."Document Type"::"Credit Memo";
    end;
}