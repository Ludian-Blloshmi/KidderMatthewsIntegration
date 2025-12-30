namespace DefaultPublisher.KidderMatthewsIntegration;

/// <summary>
/// FactBox for Appraisal Staging details
/// </summary>
page 87205 "TMC_Appraisal Staging FactBox"
{
    Caption = 'Details';
    PageType = CardPart;
    SourceTable = "TMC_Appraisal Staging";

    layout
    {
        area(content)
        {
            group(Status)
            {
                Caption = 'Status';

                field("Processing Status"; Rec."Processing Status")
                {
                    ApplicationArea = All;
                    ToolTip = 'Current processing status';
                }
                field("Error Message"; Rec."Error Message")
                {
                    ApplicationArea = All;
                    ToolTip = 'Error details';
                    MultiLine = true;
                }
            }
            group(Tracking)
            {
                Caption = 'Tracking';

                field("Imported Date Time"; Rec."Imported Date Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Import date time';
                }
                field("Processed Date Time"; Rec."Processed Date Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Processing date time';
                }
                field("BC Document No."; Rec."BC Document No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'BC document number';
                }
            }
        }
    }
}