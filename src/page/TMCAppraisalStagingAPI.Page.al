namespace DefaultPublisher.KidderMatthewsIntegration;

/// <summary>
/// API page for Power Automate to insert staging records
/// This is the entry point for SQL data into Business Central
/// </summary>
page 87206 "TMC_Appraisal Staging API"
{
    APIGroup = 'kidderMatthews';
    APIPublisher = 'tmc';
    APIVersion = 'v1.0';
    Caption = 'TMC_Appraisal Staging';
    DelayedInsert = true;
    EntityName = 'appraisalStaging';
    EntitySetName = 'appraisalStaging';
    PageType = API;
    SourceTable = "TMC_Appraisal Staging";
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
                    Editable = false;
                }
                // SQL Source Fields
                field(jobNo; Rec."Job No.")
                {
                    Caption = 'Job No.';
                }
                field(sqlInvoiceNo; Rec."SQL Invoice No.")
                {
                    Caption = 'SQL Invoice No.';
                }
                field(clientNo; Rec."Client No.")
                {
                    Caption = 'Client No.';
                }
                field(useCode; Rec."Use Code")
                {
                    Caption = 'Use Code';
                }
                field(sqlRecordId; Rec."SQL Record ID")
                {
                    Caption = 'SQL Record ID';
                }
                // Customer
                field(customerNo; Rec."Customer No.")
                {
                    Caption = 'Customer No.';
                }
                field(customerName; Rec."Customer Name")
                {
                    Caption = 'Customer Name';
                    Editable = false;
                }
                field(customerExists; Rec."Customer Exists")
                {
                    Caption = 'Customer Exists';
                    Editable = false;
                }
                // Alternative Address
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
                field(billToState; Rec."Bill-to State")
                {
                    Caption = 'Bill-to State';
                }
                field(billToPostCode; Rec."Bill-to Post Code")
                {
                    Caption = 'Bill-to Post Code';
                }
                // Appraisers
                field(appraiser1; Rec."Appraiser 1")
                {
                    Caption = 'Appraiser 1';
                }
                field(appraiser2; Rec."Appraiser 2")
                {
                    Caption = 'Appraiser 2';
                }
                field(appraiser3; Rec."Appraiser 3")
                {
                    Caption = 'Appraiser 3';
                }
                field(appraiser4; Rec."Appraiser 4")
                {
                    Caption = 'Appraiser 4';
                }
                field(appraiser5; Rec."Appraiser 5")
                {
                    Caption = 'Appraiser 5';
                }
                // Financial
                field(retainerReceived; Rec."Retainer Received")
                {
                    Caption = 'Retainer Received';
                }
                // Document Type & Routing
                field(documentType; Rec."Document Type")
                {
                    Caption = 'Document Type';
                }
                field(originalInvoiceNo; Rec."Original Invoice No.")
                {
                    Caption = 'Original Invoice No.';
                }
                field(companyField; Rec."Company Field")
                {
                    Caption = 'Company Field';
                }
                // Dates
                field(documentDate; Rec."Document Date")
                {
                    Caption = 'Document Date';
                }
                field(postingDate; Rec."Posting Date")
                {
                    Caption = 'Posting Date';
                }
                // Processing Status (read-only for external system)
                field(processingStatus; Rec."Processing Status")
                {
                    Caption = 'Processing Status';
                    Editable = false;
                }
                field(errorMessage; Rec."Error Message")
                {
                    Caption = 'Error Message';
                    Editable = false;
                }
                field(bcDocumentNo; Rec."BC Document No.")
                {
                    Caption = 'BC Document No.';
                    Editable = false;
                }
                field(processedDateTime; Rec."Processed Date Time")
                {
                    Caption = 'Processed Date Time';
                    Editable = false;
                }
                field(importedDateTime; Rec."Imported Date Time")
                {
                    Caption = 'Imported Date Time';
                    Editable = false;
                }
                field(externalSystemUpdated; Rec."External System Updated")
                {
                    Caption = 'External System Updated';
                }
                field(readyToProcess; Rec."Ready to Process")
                {
                    Caption = 'Ready to Process';
                }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Rec."Ready to Process" := true;
        Rec.Validate("Customer No.");
    end;
}