namespace DefaultPublisher.KidderMatthewsIntegration;

/// <summary>
/// API page for Power Automate to insert staging line records
/// Used to pass invoice line details (description, amount, GL account) from SQL to BC
/// </summary>
page 87207 "TMC_Appraisal Staging Line API"
{
    APIGroup = 'kidderMatthews';
    APIPublisher = 'tmc';
    APIVersion = 'v1.0';
    Caption = 'TMC_Appraisal Staging Line';
    DelayedInsert = true;
    EntityName = 'appraisalStagingLine';
    EntitySetName = 'appraisalStagingLines';
    PageType = API;
    SourceTable = "TMC_Appraisal Staging Line";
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
                field(entryNo; Rec."Entry No.")
                {
                    Caption = 'Entry No.';
                }
                field(lineNo; Rec."Line No.")
                {
                    Caption = 'Line No.';
                }
                field(type; Rec."Type")
                {
                    Caption = 'Type';
                }
                field(number; Rec."No.")
                {
                    Caption = 'No.';
                }
                field(description; Rec.Description)
                {
                    Caption = 'Description';
                }
                field(description2; Rec."Description 2")
                {
                    Caption = 'Description 2';
                }
                field(quantity; Rec.Quantity)
                {
                    Caption = 'Quantity';
                }
                field(unitPrice; Rec."Unit Price")
                {
                    Caption = 'Unit Price';
                }
                field(lineAmount; Rec."Line Amount")
                {
                    Caption = 'Line Amount';
                }
                field(vatPercent; Rec."VAT %")
                {
                    Caption = 'VAT %';
                }
                field(lineDiscountPercent; Rec."Line Discount %")
                {
                    Caption = 'Line Discount %';
                }
            }
        }
    }
}