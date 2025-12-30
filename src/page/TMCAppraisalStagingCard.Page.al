namespace DefaultPublisher.KidderMatthewsIntegration;

/// <summary>
/// Card page for Appraisal Staging record details
/// </summary>
page 87204 "TMC_Appraisal Staging Card"
{
    ApplicationArea = All;
    Caption = 'Appraisal Staging Card';
    PageType = Card;
    SourceTable = "TMC_Appraisal Staging";
    UsageCategory = Documents;

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';

                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Unique entry number';
                }
                field("Processing Status"; Rec."Processing Status")
                {
                    ApplicationArea = All;
                    ToolTip = 'Current processing status';
                    Importance = Promoted;
                }
                field("Job No."; Rec."Job No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Job number from SQL appraisal system';
                    Importance = Promoted;
                }
                field("SQL Invoice No."; Rec."SQL Invoice No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Invoice number from SQL';
                }
                field("Client No."; Rec."Client No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Client number from SQL';
                }
                field("Document Type"; Rec."Document Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Invoice or Credit Memo';
                    Importance = Promoted;
                }
                field("Original Invoice No."; Rec."Original Invoice No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'For credit memos - the original invoice this applies to';
                }
                field("Company Field"; Rec."Company Field")
                {
                    ApplicationArea = All;
                    ToolTip = 'Determines which company the transaction goes to';
                }
            }
            group(Customer)
            {
                Caption = 'Customer Information';

                field("Customer No."; Rec."Customer No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Customer number in Business Central';
                    Importance = Promoted;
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
                    Importance = Additional;
                }
            }
            group(BillTo)
            {
                Caption = 'Alternative Bill-To Address';

                field("Bill-to Name"; Rec."Bill-to Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Alternative bill-to name';
                }
                field("Bill-to Address"; Rec."Bill-to Address")
                {
                    ApplicationArea = All;
                    ToolTip = 'Alternative bill-to address';
                }
                field("Bill-to Address 2"; Rec."Bill-to Address 2")
                {
                    ApplicationArea = All;
                    ToolTip = 'Alternative bill-to address line 2';
                }
                field("Bill-to City"; Rec."Bill-to City")
                {
                    ApplicationArea = All;
                    ToolTip = 'Alternative bill-to city';
                }
                field("Bill-to State"; Rec."Bill-to State")
                {
                    ApplicationArea = All;
                    ToolTip = 'Alternative bill-to state';
                }
                field("Bill-to Post Code"; Rec."Bill-to Post Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Alternative bill-to postal code';
                }
            }
            group(Appraisers)
            {
                Caption = 'Appraisers';

                field("Appraiser 1"; Rec."Appraiser 1")
                {
                    ApplicationArea = All;
                    ToolTip = 'Primary appraiser';
                }
                field("Appraiser 2"; Rec."Appraiser 2")
                {
                    ApplicationArea = All;
                    ToolTip = 'Second appraiser';
                }
                field("Appraiser 3"; Rec."Appraiser 3")
                {
                    ApplicationArea = All;
                    ToolTip = 'Third appraiser';
                }
                field("Appraiser 4"; Rec."Appraiser 4")
                {
                    ApplicationArea = All;
                    ToolTip = 'Fourth appraiser';
                }
                field("Appraiser 5"; Rec."Appraiser 5")
                {
                    ApplicationArea = All;
                    ToolTip = 'Fifth appraiser';
                }
            }
            group(Financial)
            {
                Caption = 'Financial';

                field("Retainer Received"; Rec."Retainer Received")
                {
                    ApplicationArea = All;
                    ToolTip = 'Retainer amount received';
                }
                field("Document Date"; Rec."Document Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Document date';
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Posting date';
                }
            }
            group(Processing)
            {
                Caption = 'Processing Information';

                field("BC Document No."; Rec."BC Document No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Business Central document number after processing';
                    Importance = Promoted;
                }
                field("BC Document Type"; Rec."BC Document Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Business Central document type';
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
                    MultiLine = true;
                    Importance = Promoted;
                }
                field("Retry Count"; Rec."Retry Count")
                {
                    ApplicationArea = All;
                    ToolTip = 'Number of retry attempts';
                }
                field("External System Updated"; Rec."External System Updated")
                {
                    ApplicationArea = All;
                    ToolTip = 'Indicates if SQL was updated with BC document number';
                }
                field("SQL Record ID"; Rec."SQL Record ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Unique identifier from SQL system';
                }
            }
        }
    }

    actions
    {
        area(processing)
        {
            action(Process)
            {
                ApplicationArea = All;
                Caption = 'Process';
                Image = Process;
                ToolTip = 'Process this staging record and create BC sales document';
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;

                trigger OnAction()
                var
                    StagingMgt: Codeunit "TMC_Staging Management";
                begin
                    StagingMgt.ProcessStagingRecord(Rec);
                    CurrPage.Update(false);
                end;
            }
        }
    }
}