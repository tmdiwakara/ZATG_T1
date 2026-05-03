/*-----------------------------------------------------------*
*CDS : Consumption view for Payment Cert Summary-------------*
*------------------------------------------------------------*
*CDS Name : Z_C_PPM_PAYMENTCERTSUMMARY- ---------------------*
*CDS Description :v view for Payment Cert Summary------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Payment Cert Summary'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_PPM_PAYMENTCERTSUMMARY
  as select from Z_R_PPM_PAYMENTCERTIFICATE
{
  key  PCNumber,
  key  Project,
  key  WBSElement,
  key  PurchaseOrder,
  key  PurchaseOrderItem,
       PCText,
       @Semantics.amount.currencyCode: 'Documentcurrency' @Aggregation.default:#SUM
       PCAdvPym,
       @Semantics.amount.currencyCode: 'Documentcurrency' @Aggregation.default:#SUM
       coalesce(PCWipAm, cast(0 as zppmpccurr)) + coalesce(PCVarAd1, cast(0 as zppmpccurr)) - coalesce(PCVaRom1, cast(0 as zppmpccurr)) as PCWipAm,
       @Semantics.amount.currencyCode: 'Documentcurrency' @Aggregation.default:#SUM
       coalesce(PCMatOns, cast(0 as zppmpccurr)) - coalesce(PCMatRec, cast(0 as zppmpccurr))                                          as PCMatOns,
       @Semantics.amount.currencyCode: 'Documentcurrency' @Aggregation.default:#SUM
       PCAdvPymRec,
       @Semantics.amount.currencyCode: 'Documentcurrency' @Aggregation.default:#SUM
       PCContDed,
       @Semantics.amount.currencyCode: 'Documentcurrency' @Aggregation.default:#SUM
       PCLessRet,
       @Semantics.amount.currencyCode: 'Documentcurrency' @Aggregation.default:#SUM
       PCRevRet,
       @Semantics.amount.currencyCode: 'Documentcurrency' @Aggregation.default:#SUM
       PCNetCer,
       @Semantics.amount.currencyCode: 'Documentcurrency' @Aggregation.default:#SUM
       PCTax,
       @Semantics.amount.currencyCode: 'Documentcurrency' @Aggregation.default:#SUM
       PCTotPay,
       DocumentCurrency
}
where
  PCStatus <> '5'
