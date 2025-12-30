namespace DefaultPublisher.KidderMatthewsIntegration;

using Microsoft.Sales.History;

/// <summary>
/// Table extension to add appraiser fields to posted Sales Credit Memo Header
/// Ensures appraiser data is preserved when credit memo is posted
/// </summary>
tableextension 87202 "TMC_SalesCrMemoHeader" extends "Sales Cr.Memo Header"
{
    AllowInCustomizations = AsReadWrite;

    fields
    {
        field(87200; "TMC_Appraiser 1"; Text[100])
        {
            Caption = 'Appraiser 1';
            DataClassification = CustomerContent;
        }
        field(87201; "TMC_Appraiser 2"; Text[100])
        {
            Caption = 'Appraiser 2';
            DataClassification = CustomerContent;
        }
        field(87202; "TMC_Appraiser 3"; Text[100])
        {
            Caption = 'Appraiser 3';
            DataClassification = CustomerContent;
        }
        field(87203; "TMC_Appraiser 4"; Text[100])
        {
            Caption = 'Appraiser 4';
            DataClassification = CustomerContent;
        }
        field(87204; "TMC_Appraiser 5"; Text[100])
        {
            Caption = 'Appraiser 5';
            DataClassification = CustomerContent;
        }
        field(87205; "TMC_SQL Job No"; Text[50])
        {
            Caption = 'SQL Job No.';
            DataClassification = CustomerContent;
            ToolTip = 'Job Number from SQL appraisal system';
        }
    }
}