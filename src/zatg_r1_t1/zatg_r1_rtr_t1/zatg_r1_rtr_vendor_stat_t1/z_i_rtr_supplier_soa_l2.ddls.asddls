/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_SUPPLIER_SOA_L1--------------------------*
*CDS Description : Extract from  CDS Z_I_RTR_SUPPLIER_SOA_L1-*
*------------------------------------------------------------*
*Created---------- | ----Date----|Change#/Transport ---------*
*Asiri M (TM6535)  |  20250620  | DS4K901930 ----------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Layer 2 CDS on top of Z_I_TEST_L1'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RTR_SUPPLIER_SOA_L2
  as select from Z_I_RTR_SUPPLIER_SOA_L12
{
  key  CompanyCode,
  key  Supplier,
  key  FiscalYear,
  key  DocumentNumber,  
       PostingDate,
       WBSElement,
       PaymentTerm,
       OrgDocumentNum,
       CurrencyCode,
       @DefaultAggregation: #SUM
       @Semantics.amount.currencyCode: 'CurrencyCode'
       sum(AmountInFuncCurcy) as AmountInFuncCurcy,
       @Semantics.amount.currencyCode: 'CurrencyCode'
       sum(AdvancePaid)       as AdvancePaid,
       @Semantics.amount.currencyCode: 'CurrencyCode'
       sum(RetentionPayable)  as RetentionPayable
}
group by
  CompanyCode,
  Supplier,
  FiscalYear,
  DocumentNumber,  
  PostingDate,
  WBSElement,
  PaymentTerm,
  OrgDocumentNum,
  CurrencyCode
