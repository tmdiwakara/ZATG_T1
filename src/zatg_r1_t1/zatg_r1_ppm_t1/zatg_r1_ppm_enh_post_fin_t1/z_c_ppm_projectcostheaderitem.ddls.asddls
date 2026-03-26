@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Project Cost Header Item'
@Metadata.ignorePropagatedAnnotations: false
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_PPM_ProjectCostHeaderItem as projection on Z_I_PPM_ProjectCostHeaderItem
{
    key ReportNumber,
    key WBSElement,
    key ProjectType,
    WBSDescription,
    CumulCertifToDate,
    CumulInternalValue,
    WorkInProgress,
    ForecastFinalValue,
    ForecastFinalCost,
    ForecastFinalMargin,
    ForecastFinalMargin_F,
    CumulValueToDate,
    PreviousMonthValue,
    CurrentMonthValue,
    CumulMarginToDate,
    PreviousMargin,
    CurrentMonthMargin,
    FinishingFund,
    TransactionCurrency,
    /* Associations */
    _Header : redirected to parent Z_C_PPM_ProjectCostRptHeader
}
