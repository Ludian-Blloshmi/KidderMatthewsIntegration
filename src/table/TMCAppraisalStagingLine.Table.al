namespace DefaultPublisher.KidderMatthewsIntegration;

using Microsoft.Sales.Document;
using Microsoft.Finance.GeneralLedger.Account;
using Microsoft.Inventory.Item;
using Microsoft.Projects.Resources.Resource;

/// <summary>
/// Staging table for appraisal invoice lines
/// Stores line-level details (description, amounts, GL accounts) for creating invoice lines
/// </summary>
table 87201 "TMC_Appraisal Staging Line"
{
    Caption = 'TMC_Appraisal Staging Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            DataClassification = SystemMetadata;
            TableRelation = "TMC_Appraisal Staging";
        }
        field(2; "Line No."; Integer)
        {
            Caption = 'Line No.';
            DataClassification = SystemMetadata;
        }
        field(10; "Type"; Enum "Sales Line Type")
        {
            Caption = 'Type';
            DataClassification = CustomerContent;
        }
        field(11; "No."; Code[20])
        {
            Caption = 'No.';
            DataClassification = CustomerContent;
            ToolTip = 'G/L Account, Item, or Resource number';

            trigger OnValidate()
            var
                GLAccount: Record "G/L Account";
                Item: Record Item;
                Resource: Record Resource;
            begin
                case "Type" of
                    "Type"::"G/L Account":
                        if GLAccount.Get("No.") then
                            Description := GLAccount.Name;
                    "Type"::Item:
                        if Item.Get("No.") then
                            Description := Item.Description;
                    "Type"::Resource:
                        if Resource.Get("No.") then
                            Description := Resource.Name;
                end;
            end;
        }
        field(12; Description; Text[100])
        {
            Caption = 'Description';
            DataClassification = CustomerContent;
        }
        field(13; "Description 2"; Text[50])
        {
            Caption = 'Description 2';
            DataClassification = CustomerContent;
        }
        field(20; Quantity; Decimal)
        {
            Caption = 'Quantity';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 5;
        }
        field(21; "Unit Price"; Decimal)
        {
            Caption = 'Unit Price';
            DataClassification = CustomerContent;
            AutoFormatType = 2;
        }
        field(22; "Line Amount"; Decimal)
        {
            Caption = 'Line Amount';
            DataClassification = CustomerContent;
            AutoFormatType = 1;
        }
        field(30; "VAT %"; Decimal)
        {
            Caption = 'VAT %';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 5;
        }
        field(31; "Line Discount %"; Decimal)
        {
            Caption = 'Line Discount %';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 5;
        }
    }

    keys
    {
        key(PK; "Entry No.", "Line No.")
        {
            Clustered = true;
        }
    }
}