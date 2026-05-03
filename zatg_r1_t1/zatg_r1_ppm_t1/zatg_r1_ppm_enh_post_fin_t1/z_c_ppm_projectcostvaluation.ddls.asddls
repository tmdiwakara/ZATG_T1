@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Project Cost Valuation'
@Metadata.ignorePropagatedAnnotations: false
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_PPM_ProjectCostValuation as  projection on Z_I_PPM_ProjectCostValuation
{
    key ReportNumber,
    key WBSElement,
    WBSDescription,
    CumulCertifToDate,
    PreviouslyCertified,
    Movement,
    CumulInternalValuation,
    PrevInternalValuation,
    CurrentMonthValue,
    WorkInProgress,
    InterDivCertifDeduction,
    Overclaims,
    Underclaims,
    SundryIncome,
    TransactionCurrency,
    /* Associations */
    _Header : redirected to parent Z_C_PPM_ProjectCostRptHeader
}
