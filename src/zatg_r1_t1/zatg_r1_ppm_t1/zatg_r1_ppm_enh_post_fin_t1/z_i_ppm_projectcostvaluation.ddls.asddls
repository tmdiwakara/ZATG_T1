@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Project Cost Valuation'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_ProjectCostValuation
  as select from zppm_vcvr
  
  association to I_WBSElementData_2                  as _WBSElement on _WBSElement.WBSElementInternalID = $projection.WBSElement
  
  association to parent Z_R_PPM_ProjectCostRptHeader as _Header on _Header.ReportNumber = $projection.ReportNumber

{
  key zhcvrnum  as ReportNumber,
  key cast ( zvcvrwbs1 as ps_s4_pspnr preserving type )  as WBSElement,
      _WBSElement.WBSDescription,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zvcvrcctd as CumulCertifToDate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zvcvrpc   as PreviouslyCertified,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zvcvrmm   as Movement,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zvcvrciv  as CumulInternalValuation,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zvcvrpiv  as PrevInternalValuation,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zvcvrcmv  as CurrentMonthValue,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zvcvrwip  as WorkInProgress,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zvcvricd  as InterDivCertifDeduction,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zvcvrovc  as Overclaims,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zvcvrunc  as Underclaims,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zvcvrsnd  as SundryIncome,
      waerk     as TransactionCurrency,
      
      _Header

}
