namespace DefaultPublisher.KidderMatthewsIntegration;

/// <summary>
/// Permission set for Kidder Matthews Integration objects
/// </summary>
permissionset 87200 "TMC_Integration"
{
    Caption = 'TMC Integration Permissions';
    Assignable = true;

    Permissions =
        tabledata "TMC_Appraisal Staging" = RIMD,
        tabledata "TMC_Appraisal Staging Line" = RIMD,
        table "TMC_Appraisal Staging" = X,
        table "TMC_Appraisal Staging Line" = X,
        page "TMC_Appraisal Staging List" = X,
        page "TMC_Appraisal Staging Card" = X,
        page "TMC_Appraisal Staging FactBox" = X,
        page "TMC_Appraisal Staging API" = X,
        page "TMC_Appraisal Staging Line API" = X,
        page "TMC_KM Sales Invoice API" = X,
        page "TMC_Sales Credit Memo API" = X,
        page "TMC_Invoice Payment Status API" = X,
        codeunit "TMC_Integration Management" = X,
        codeunit "TMC_Sales Post Subscriber" = X,
        codeunit "TMC_Staging Management" = X;
}