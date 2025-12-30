namespace DefaultPublisher.KidderMatthewsIntegration;

using Microsoft.Sales.Document;

/// <summary>
/// Extends Sales Header table to add 5 Appraiser fields for Kidder Matthews integration
/// These fields store appraiser names from Azure SQL appraisal system
/// </summary>
tableextension 87200 "TMC_SalesHeader" extends "Sales Header"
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
            ToolTip = 'Job Number from SQL appraisal system - used for reference and duplicate prevention';
        }
    }
}