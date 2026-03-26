@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Project Cost Header Item Data'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_PPM_ProjCostHeaderItemData
  as select from Z_I_PPM_ProjCostHeaderItemData

  association to parent Z_C_PPM_ProjCostHeaderData as _Header on _Header.ProjectInternalID = $projection.ProjectInternalID
   association to Z_I_PPM_LatestProjCostReport as _Latest on $projection.ProjectInternalID = _Latest.ProjectNumber
   
{
  key ProjectInternalID,
  key WBSElementInternalID as WBSElement,
      WBSDescription,
      ProjectType,
      ProjectExternalID,
      //ProjectDescription,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as ReportNumber,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as CumulCertifToDate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as CumulInternalValue,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as WorkInProgress,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as ForecastFinalValue,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as ForecastFinalCost,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as ForecastFinalMargin,
      '1' as ForecastFinalMargin_F,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as CumulValueToDate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Latest._Valuation[1:WBSElement=$projection.wbselement].CumulInternalValuation as PreviousMonthValue,
      //cast (0 as abap.curr( 13, 2 )) as PreviousMonthValue,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as CurrentMonthValue,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as CumulMarginToDate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Latest._HeaderItem[1:WBSElement=$projection.wbselement].CurrentMonthMargin as PreviousMargin,
      //cast (0 as abap.curr( 13, 2 )) as PreviousMargin,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as CurrentMonthMargin,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as FinishingFund,
      
      _Header.TransactionCurrency,

      //@Aggregation.default:#SUM

      _Header
}
