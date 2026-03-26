/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_SUPPLIER_SOA_L1--------------------------*
*CDS Description : Extract from  CDS Z_I_RTR_SUPPLIER_SOA_L3-*
*------------------------------------------------------------*
*Created---------- | ----Date----|Change#/Transport ---------*
*Asiri M (TM6535)  |  20250620  | DS4K901930 ----------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Adding correspond to the Z_I_TEST_L3'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RTR_SUPPLIER_SOA_L4
  as select from Z_I_RTR_SUPPLIER_SOA_L3
{
  key CompanyCode,
  key Supplier,
  key FiscalYear,
  key DocumentNumber,
      'ZATG2'                                            as Correspondence,
      ' '                                                as RequestDate,
      PostingDate,
      WBSElement,
      WBSElementInternalID ,
//      cast ( WBSElement as ps_s4_pspnr preserving type ) as WBSElement,
      CompanyCodeName,
      WBSDescription,
      SupplierFullName,
      PaymentTerm,
      CurrencyCode,
      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'CurrencyCode'
      AmountInFuncCurcy,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      AdvancePaid,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      RetentionPayable
}
