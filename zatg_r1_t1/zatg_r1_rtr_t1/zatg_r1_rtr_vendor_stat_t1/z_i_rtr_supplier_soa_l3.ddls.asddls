/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_SUPPLIER_SOA_L1--------------------------*
*CDS Description : Extract from  CDS Z_I_RTR_SUPPLIER_SOA_L2-*
*------------------------------------------------------------*
*Created---------- | ----Date----|Change#/Transport ---------*
*Asiri M (TM6535)  |  20250620  | DS4K901930 ----------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Z_I_TEST_L2 joing other views'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RTR_SUPPLIER_SOA_L3
  as select from Z_I_RTR_SUPPLIER_SOA_L2
  association [0..1] to I_CompanyCode  as _CompanyCode  on $projection.CompanyCode = _CompanyCode.CompanyCode
  association [0..1] to I_Supplier     as _Supplier     on $projection.Supplier = _Supplier.Supplier
//  association [0..1] to Z_I_WBSElement as _I_WBSElement on $projection.WBSElementInternalID = _I_WBSElement.WBSElementInternalID
 association [0..1] to I_WBSElementData_2 as _I_WBSElement on $projection.WBSElement2 = _I_WBSElement.WBSElementInternalID
{
  key CompanyCode,
  key Supplier,
  key FiscalYear,
  key DocumentNumber,
      PostingDate,
      WBSElement as WBSElement2,
//      WBSElement               as WBSElementInternalID,
      _I_WBSElement.WBSElementInternalID,
      OrgDocumentNum,
      _CompanyCode.CompanyCodeName,
      _I_WBSElement.WBSElementExternalID as WBSElement,
      _I_WBSElement.WBSDescription,
      _Supplier.SupplierFullName,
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
