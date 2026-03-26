@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Project Cost Valuation Data'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_PPM_ProjCostValuationData
  as select from Z_I_PPM_ProjCostHeaderItemData


  association to parent Z_C_PPM_ProjCostHeaderData as _Header on _Header.ProjectInternalID = $projection.ProjectInternalID
  association to Z_I_PPM_LatestProjCostReport      as _Latest on $projection.ProjectInternalID = _Latest.ProjectNumber

{
  key ProjectInternalID,
  key WBSElementInternalID           as WBSElement,
      WBSDescription,
      //WBSElement,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as ReportNumber,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      //cast (0 as abap.curr( 13, 2 )) as CumulCertifToDate,
      CumulativeToDate as CumulCertifToDate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      //cast (0 as abap.curr( 13, 2 )) as PreviouslyCertified,
      _Latest._Valuation[1:WBSElement=$projection.wbselement].CumulCertifToDate as PreviouslyCertified,
      
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as Movement,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as CumulInternalValuation,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      //cast (0 as abap.curr( 13, 2 )) as PrevInternalValuation,
      _Latest._Valuation[1:WBSElement=$projection.wbselement].CumulInternalValuation as PrevInternalValuation,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as CurrentMonthValue,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as WorkInProgress,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as InterDivCertifDeduction,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as Overclaims,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as Underclaims,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 )) as SundryIncome,


      _Header.TransactionCurrency,

      _Header
}
