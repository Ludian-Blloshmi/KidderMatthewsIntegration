namespace DefaultPublisher.KidderMatthewsIntegration;

using Microsoft.Sales.Document;

/// <summary>
/// List page for Appraisal Staging records
/// Allows monitoring and manual processing of staged records
/// </summary>
page 87203 "TMC_Appraisal Staging List"
{
    ApplicationArea = All;
    Caption = 'Appraisal Staging';
    PageType = List;
    SourceTable = "TMC_Appraisal Staging";
    UsageCategory = Lists;
    CardPageId = "TMC_Appraisal Staging Card";
    Editable = false;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Unique entry number for this staging record';
                }
                field("Processing Status"; Rec."Processing Status")
                {
                    ApplicationArea = All;
                    ToolTip = 'Current processing status';
                    StyleExpr = StatusStyle;
                }
                field("Job No."; Rec."Job No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Job number from SQL appraisal system';
                }
                field("Customer No."; Rec."Customer No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Customer number in Business Central';
                }
                field("Customer Name"; Rec."Customer Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Customer name';
                }
                field("Customer Exists"; Rec."Customer Exists")
                {
                    ApplicationArea = All;
                    ToolTip = 'Indicates if customer exists in BC';
                }
                field("Document Type"; Rec."Document Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Invoice or Credit Memo';
                }
                field("BC Document No."; Rec."BC Document No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'BC Invoice/Credit Memo number after processing';
                }
                field("Imported Date Time"; Rec."Imported Date Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'When this record was imported from SQL';
                }
                field("Processed Date Time"; Rec."Processed Date Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'When this record was processed into BC';
                }
                field("Error Message"; Rec."Error Message")
                {
                    ApplicationArea = All;
                    ToolTip = 'Error details if processing failed';
                    Style = Attention;
                    StyleExpr = Rec."Processing Status" = Rec."Processing Status"::Error;
                }
                field("External System Updated"; Rec."External System Updated")
                {
                    ApplicationArea = All;
                    ToolTip = 'Indicates if SQL was updated with BC document number';
                }
            }
        }
        area(factboxes)
        {
            part(Details; "TMC_Appraisal Staging FactBox")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(processing)
        {
            action(ProcessRecord)
            {
                ApplicationArea = All;
                Caption = 'Process Record';
                Image = Process;
                ToolTip = 'Process this staging record and create BC sales document';
                Enabled = CanProcess;

                trigger OnAction()
                var
                    StagingMgt: Codeunit "TMC_Staging Management";
                begin
                    StagingMgt.ProcessStagingRecord(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ProcessPending)
            {
                ApplicationArea = All;
                Caption = 'Process All Pending';
                Image = Process;
                ToolTip = 'Process all pending staging records';

                trigger OnAction()
                var
                    StagingMgt: Codeunit "TMC_Staging Management";
                begin
                    StagingMgt.ProcessPendingRecords();
                    CurrPage.Update(false);
                end;
            }
            action(ResetToPending)
            {
                ApplicationArea = All;
                Caption = 'Reset to Pending';
                Image = ResetStatus;
                ToolTip = 'Reset error records back to pending for reprocessing';
                Enabled = Rec."Processing Status" = Rec."Processing Status"::Error;

                trigger OnAction()
                begin
                    Rec."Processing Status" := Rec."Processing Status"::Pending;
                    Rec."Error Message" := '';
                    Rec."Retry Count" += 1;
                    Rec.Modify(true);
                    CurrPage.Update(false);
                end;
            }
            action(ViewBCDocument)
            {
                ApplicationArea = All;
                Caption = 'View BC Document';
                Image = Document;
                ToolTip = 'Open the created BC sales document';
                Enabled = Rec."BC Document No." <> '';

                trigger OnAction()
                var
                    SalesHeader: Record "Sales Header";
                begin
                    if Rec."BC Document No." <> '' then begin
                        SalesHeader.SetRange("Document Type", Rec."BC Document Type");
                        SalesHeader.SetRange("No.", Rec."BC Document No.");
                        if SalesHeader.FindFirst() then
                            Page.Run(Page::"Sales Invoice", SalesHeader);
                    end;
                end;
            }
        }
        area(navigation)
        {
            action(ShowErrors)
            {
                ApplicationArea = All;
                Caption = 'Show Errors Only';
                Image = ErrorLog;
                ToolTip = 'Filter to show only error records';

                trigger OnAction()
                begin
                    Rec.SetRange("Processing Status", Rec."Processing Status"::Error);
                    CurrPage.Update(false);
                end;
            }
            action(ShowAll)
            {
                ApplicationArea = All;
                Caption = 'Show All';
                Image = ClearFilter;
                ToolTip = 'Clear filters and show all records';

                trigger OnAction()
                begin
                    Rec.SetRange("Processing Status");
                    CurrPage.Update(false);
                end;
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process';

                actionref(ProcessRecord_Promoted; ProcessRecord)
                {
                }
                actionref(ProcessPending_Promoted; ProcessPending)
                {
                }
                actionref(ResetToPending_Promoted; ResetToPending)
                {
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        UpdateStyle();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CanProcess := (Rec."Processing Status" in [Rec."Processing Status"::Pending, Rec."Processing Status"::Error])
                      and (Rec."Customer No." <> '');
    end;

    local procedure UpdateStyle()
    begin
        case Rec."Processing Status" of
            Rec."Processing Status"::Pending:
                StatusStyle := 'Standard';
            Rec."Processing Status"::"In Process":
                StatusStyle := 'Ambiguous';
            Rec."Processing Status"::Processed:
                StatusStyle := 'Favorable';
            Rec."Processing Status"::Error:
                StatusStyle := 'Unfavorable';
            Rec."Processing Status"::Duplicate:
                StatusStyle := 'Subordinate';
        end;
    end;

    var
        StatusStyle: Text;
        CanProcess: Boolean;
}