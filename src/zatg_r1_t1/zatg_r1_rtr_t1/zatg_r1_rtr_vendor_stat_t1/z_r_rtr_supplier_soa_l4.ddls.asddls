/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_SUPPLIER_SOA_L1--------------------------*
*CDS Description : Extract from  CDS Z_I_RTR_SUPPLIER_SOA_L4-*
*------------------------------------------------------------*
*Created---------- | ----Date----|Change#/Transport ---------*
*Asiri M (TM6535)  |  20250620  | DS4K901930 ----------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Rootview entity Z_I_RTR_SUPPLIER_SOA_L4'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_RTR_SUPPLIER_SOA_L4
  as select from Z_I_RTR_SUPPLIER_SOA_L4
{
  key CompanyCode,
  key Supplier,
  key FiscalYear,
  key DocumentNumber,
      Correspondence,
      PostingDate,
      WBSElement,
      WBSElementInternalID,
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
