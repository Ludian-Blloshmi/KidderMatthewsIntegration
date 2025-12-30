namespace DefaultPublisher.KidderMatthewsIntegration;

using Microsoft.Sales.History;

/// <summary>
/// Extends Posted Sales Credit Memo page to display Kidder Matthews appraiser fields
/// </summary>
pageextension 87204 "TMC_Posted Sales Cr Memo Ext" extends "Posted Sales Credit Memo"
{
    layout
    {
        addafter("External Document No.")
        {
            field("TMC_SQL Job No"; Rec."TMC_SQL Job No")
            {
                ApplicationArea = All;
                ToolTip = 'Job Number from SQL appraisal system';
                Importance = Additional;
            }
        }
        addlast(General)
        {
            group("TMC_Appraisers")
            {
                Caption = 'Appraisers';
                field("TMC_Appraiser 1"; Rec."TMC_Appraiser 1")
                {
                    ApplicationArea = All;
                    ToolTip = 'Primary Appraiser';
                }
                field("TMC_Appraiser 2"; Rec."TMC_Appraiser 2")
                {
                    ApplicationArea = All;
                    ToolTip = 'Second Appraiser';
                }
                field("TMC_Appraiser 3"; Rec."TMC_Appraiser 3")
                {
                    ApplicationArea = All;
                    ToolTip = 'Third Appraiser';
                }
                field("TMC_Appraiser 4"; Rec."TMC_Appraiser 4")
                {
                    ApplicationArea = All;
                    ToolTip = 'Fourth Appraiser';
                }
                field("TMC_Appraiser 5"; Rec."TMC_Appraiser 5")
                {
                    ApplicationArea = All;
                    ToolTip = 'Fifth Appraiser';
                }
            }
        }
    }
}