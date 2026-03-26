/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_SUPPLIER_SOA_L1--------------------------*
*CDS Description : Extract from  CDS Z_R_RTR_SUPPLIER_SOA_L4-*
*------------------------------------------------------------*
*Created---------- | ----Date----|Change#/Transport ---------*
*Asiri M (TM6535)  |  20250620  | DS4K901930 ----------------*
*Description : Projection on Root view-----------------------*
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption for Z_R_RTR_SUPPLIER_SOA_L4'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_RTR_SUPPLIER_SOA_L4
  provider contract transactional_query
  as projection on Z_R_RTR_SUPPLIER_SOA_L4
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
      @Semantics.amount.currencyCode: 'CurrencyCode'
      AmountInFuncCurcy
}
