namespace DefaultPublisher.KidderMatthewsIntegration;

using Microsoft.Sales.Document;
using Microsoft.Integration.Graph;

/// <summary>
/// Custom API page for creating Sales Invoices from Azure SQL via Power Automate
/// Exposes fields needed for Kidder Matthews appraisal integration
/// </summary>
page 87200 "TMC_KM Sales Invoice API"
{
    APIGroup = 'kidderMatthews';
    APIPublisher = 'tmc';
    APIVersion = 'v1.0';
    Caption = 'TMC_Sales Invoice';
    DelayedInsert = true;
    EntityName = 'salesInvoiceList';
    EntitySetName = 'salesInvoicesList';
    PageType = API;
    SourceTable = "Sales Header";
    SourceTableView = where("Document Type" = const(Invoice));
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
                field(documentDate; Rec."Document Date")
                {
                    Caption = 'Document Date';
                }
                field(postingDate; Rec."Posting Date")
                {
                    Caption = 'Posting Date';
                }
                field(dueDate; Rec."Due Date")
                {
                    Caption = 'Due Date';
                }
                // Bill-to fields for alternative address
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
                field(billToCountryRegionCode; Rec."Bill-to Country/Region Code")
                {
                    Caption = 'Bill-to Country/Region Code';
                }
                // Prepayment for Retainer
                // field(prepaymentAmount; Rec."Prepayment Amount")
                // {
                //     Caption = 'Prepayment Amount';
                // }
                field(prepaymentDueDate; Rec."Prepayment Due Date")
                {
                    Caption = 'Prepayment Due Date';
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
            part(salesInvoiceLines; "Sales Order Subform")
            {
                Caption = 'Lines';
                EntityName = 'salesInvoiceLine';
                EntitySetName = 'salesInvoiceLines';
                SubPageLink = "Document No." = field("No.");
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Rec."Document Type" := Rec."Document Type"::Invoice;
    end;
}