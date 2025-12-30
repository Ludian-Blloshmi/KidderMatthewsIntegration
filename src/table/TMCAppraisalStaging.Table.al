namespace DefaultPublisher.KidderMatthewsIntegration;

using Microsoft.Sales.Document;
using Microsoft.Sales.Customer;
using Microsoft.Foundation.Address;

/// <summary>
/// Staging table for appraisal data from Azure SQL
/// Stores incoming records before creating BC sales documents
/// </summary>
table 87200 "TMC_Appraisal Staging"
{
    Caption = 'TMC_Appraisal Staging';
    DataClassification = CustomerContent;
    DrillDownPageId = "TMC_Appraisal Staging List";
    LookupPageId = "TMC_Appraisal Staging List";
    AllowInCustomizations = AsReadWrite;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            DataClassification = SystemMetadata;
        }

        // SQL Source Fields
        field(10; "Job No."; Code[50])
        {
            Caption = 'Job No.';
            DataClassification = CustomerContent;
        }
        field(11; "SQL Invoice No."; Code[50])
        {
            Caption = 'SQL Invoice No.';
            DataClassification = CustomerContent;
        }
        field(12; "Client No."; Code[50])
        {
            Caption = 'Client No.';
            DataClassification = CustomerContent;
        }
        field(13; "Use Code"; Code[20])
        {
            Caption = 'Use Code';
            DataClassification = CustomerContent;
        }

        // Customer & Address Information
        field(20; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            TableRelation = Customer;
            DataClassification = CustomerContent;

            trigger OnValidate()
            var
                Customer: Record Customer;
                CustomerNotExistErr: Label 'Customer %1 does not exist in Business Central', Comment = '%1 = Customer No.';
            begin
                if "Customer No." <> '' then
                    if Customer.Get("Customer No.") then begin
                        "Customer Name" := Customer.Name;
                        "Customer Exists" := true;
                    end else begin
                        "Customer Name" := '';
                        "Customer Exists" := false;
                        if "Processing Status" = "Processing Status"::Pending then
                            "Processing Status" := "Processing Status"::Error;
                        "Error Message" := StrSubstNo(CustomerNotExistErr, "Customer No.");
                    end;
            end;
        }
        field(21; "Customer Name"; Text[100])
        {
            Caption = 'Customer Name';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(22; "Customer Exists"; Boolean)
        {
            Caption = 'Customer Exists';
            DataClassification = CustomerContent;
            Editable = false;
        }

        // Alternative Bill-To Address
        field(30; "Bill-to Name"; Text[100])
        {
            Caption = 'Bill-to Name';
            DataClassification = CustomerContent;
        }
        field(31; "Bill-to Address"; Text[100])
        {
            Caption = 'Bill-to Address';
            DataClassification = CustomerContent;
        }
        field(32; "Bill-to Address 2"; Text[50])
        {
            Caption = 'Bill-to Address 2';
            DataClassification = CustomerContent;
        }
        field(33; "Bill-to City"; Text[30])
        {
            Caption = 'Bill-to City';
            DataClassification = CustomerContent;
        }
        field(34; "Bill-to State"; Text[30])
        {
            Caption = 'Bill-to State';
            DataClassification = CustomerContent;
        }
        field(35; "Bill-to Post Code"; Code[20])
        {
            Caption = 'Bill-to Post Code';
            DataClassification = CustomerContent;
        }
        field(36; "Bill-to Country/Region Code"; Code[10])
        {
            Caption = 'Bill-to Country/Region Code';
            TableRelation = "Country/Region";
            DataClassification = CustomerContent;
        }

        // Appraiser Fields
        field(40; "Appraiser 1"; Text[100])
        {
            Caption = 'Appraiser 1';
            DataClassification = CustomerContent;
        }
        field(41; "Appraiser 2"; Text[100])
        {
            Caption = 'Appraiser 2';
            DataClassification = CustomerContent;
        }
        field(42; "Appraiser 3"; Text[100])
        {
            Caption = 'Appraiser 3';
            DataClassification = CustomerContent;
        }
        field(43; "Appraiser 4"; Text[100])
        {
            Caption = 'Appraiser 4';
            DataClassification = CustomerContent;
        }
        field(44; "Appraiser 5"; Text[100])
        {
            Caption = 'Appraiser 5';
            DataClassification = CustomerContent;
        }

        // Financial Fields
        field(50; "Retainer Received"; Decimal)
        {
            Caption = 'Retainer Received';
            DataClassification = CustomerContent;
        }

        // Document Type & Routing
        field(60; "Document Type"; Option)
        {
            Caption = 'Document Type';
            OptionMembers = Invoice,"Credit Memo";
            OptionCaption = 'Invoice,Credit Memo';
            DataClassification = CustomerContent;
        }
        field(61; "Original Invoice No."; Code[20])
        {
            Caption = 'Original Invoice No.';
            DataClassification = CustomerContent;
            ToolTip = 'For credit memos - the original invoice this applies to';
        }
        field(62; "Company Field"; Option)
        {
            Caption = 'Company Field';
            OptionMembers = " ","Company 1","Company 2";
            OptionCaption = ' ,Company 1,Company 2';
            DataClassification = CustomerContent;
        }

        // Date Fields
        field(70; "Document Date"; Date)
        {
            Caption = 'Document Date';
            DataClassification = CustomerContent;
        }
        field(71; "Posting Date"; Date)
        {
            Caption = 'Posting Date';
            DataClassification = CustomerContent;
        }

        // Processing Control Fields
        field(100; "Processing Status"; Option)
        {
            Caption = 'Processing Status';
            OptionMembers = Pending,"In Process",Processed,Error,Duplicate;
            OptionCaption = 'Pending,In Process,Processed,Error,Duplicate';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(101; "Error Message"; Text[250])
        {
            Caption = 'Error Message';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(102; "BC Document No."; Code[20])
        {
            Caption = 'BC Document No.';
            DataClassification = CustomerContent;
            Editable = false;
            ToolTip = 'Business Central Invoice/Credit Memo number after processing';
        }
        field(103; "BC Document Type"; Enum "Sales Document Type")
        {
            Caption = 'BC Document Type';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(104; "Processed Date Time"; DateTime)
        {
            Caption = 'Processed Date Time';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(105; "Imported Date Time"; DateTime)
        {
            Caption = 'Imported Date Time';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(106; "Ready to Process"; Boolean)
        {
            Caption = 'Ready to Process';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                if "Ready to Process" and ("Processing Status" = "Processing Status"::Pending) then
                    Validate("Customer No.");
            end;
        }
        field(107; "Retry Count"; Integer)
        {
            Caption = 'Retry Count';
            DataClassification = CustomerContent;
            Editable = false;
        }

        // External System Tracking
        field(110; "SQL Record ID"; Text[100])
        {
            Caption = 'SQL Record ID';
            DataClassification = CustomerContent;
            ToolTip = 'Unique identifier from SQL system for reconciliation';
        }
        field(111; "External System Updated"; Boolean)
        {
            Caption = 'External System Updated';
            DataClassification = CustomerContent;
            Editable = false;
            ToolTip = 'Indicates if SQL was updated with BC Document No.';
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(JobNo; "Job No.")
        {
        }
        key(Status; "Processing Status", "Ready to Process")
        {
        }
        key(ProcessedDateTime; "Processed Date Time")
        {
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "Entry No.", "Job No.", "Customer No.", "Processing Status")
        {
        }
    }

    trigger OnInsert()
    begin
        if "Imported Date Time" = 0DT then
            "Imported Date Time" := CurrentDateTime;

        if "Processing Status" = "Processing Status"::Pending then  // Initialize default status
            "Processing Status" := "Processing Status"::Pending;
    end;
}