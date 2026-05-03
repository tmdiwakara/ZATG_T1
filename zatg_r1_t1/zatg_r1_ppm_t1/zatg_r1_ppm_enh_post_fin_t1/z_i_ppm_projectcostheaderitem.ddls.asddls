@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Project Cost Header Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_ProjectCostHeaderItem
  as select from zppm_hcvr1

  association to I_WBSElementData_2                  as _WBSElement on _WBSElement.WBSElementInternalID = $projection.WBSElement
  association to parent Z_R_PPM_ProjectCostRptHeader as _Header     on _Header.ReportNumber = $projection.ReportNumber

{
  key  zhcvrnum                                      as ReportNumber,
  key  cast ( pspnr as ps_s4_pspnr preserving type ) as WBSElement,
  key  prart                                         as ProjectType,
       _WBSElement.WBSDescription,
       @Semantics.amount.currencyCode: 'TransactionCurrency'
       zhcvr1cctd                                    as CumulCertifToDate,
       @Semantics.amount.currencyCode: 'TransactionCurrency'
       zhcvr1civl                                    as CumulInternalValue,
       @Semantics.amount.currencyCode: 'TransactionCurrency'
       zhcvr1wip                                     as WorkInProgress,
       @Semantics.amount.currencyCode: 'TransactionCurrency'
       zhcvr1ffv                                     as ForecastFinalValue,
       @Semantics.amount.currencyCode: 'TransactionCurrency'
       zhcvr1ffc                                     as ForecastFinalCost,
       @Semantics.amount.currencyCode: 'TransactionCurrency'
       zhcvr1ffm                                     as ForecastFinalMargin,
       zhcvr1ffmp                                    as ForecastFinalMargin_F,
       @Semantics.amount.currencyCode: 'TransactionCurrency'
       zhcvr1cvtd                                    as CumulValueToDate,
       @Semantics.amount.currencyCode: 'TransactionCurrency'
       zhcvr1pmvl                                    as PreviousMonthValue,
       @Semantics.amount.currencyCode: 'TransactionCurrency'
       zhcvr1cmvl                                    as CurrentMonthValue,
       @Semantics.amount.currencyCode: 'TransactionCurrency'
       zhcvr1cmtd                                    as CumulMarginToDate,
       @Semantics.amount.currencyCode: 'TransactionCurrency'
       zhcvr1pm                                      as PreviousMargin,
       @Semantics.amount.currencyCode: 'TransactionCurrency'
       zhcvr1cmm                                     as CurrentMonthMargin,
       @Semantics.amount.currencyCode: 'TransactionCurrency'
       zhcvr1ff                                      as FinishingFund,
       waerk                                         as TransactionCurrency,

       _Header

}
