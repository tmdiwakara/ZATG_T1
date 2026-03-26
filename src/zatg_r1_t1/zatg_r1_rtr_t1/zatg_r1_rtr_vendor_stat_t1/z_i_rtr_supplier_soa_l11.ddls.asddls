/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_SUPPLIER_SOA_L1--------------------------*
*CDS Description : Assocoate RSEG table----------------------*
*------------------------------------------------------------*
*Created---------- | ----Date----|Change#/Transport ---------*
*Asiri M (TM6535)  |  20250620  | DS4K901930 ----------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Associate view'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RTR_SUPPLIER_SOA_L11
  as select from Z_I_RTR_SUPPLIER_SOA_L1
  association [0..1] to Z_C_Purdoclistinvoiceitem as _RSEG  on  $projection.OrgDocumentNum = _RSEG.InvoiceReference
                                                            and $projection.FiscalYear     = _RSEG.InvoiceReferenceFiscalYear
  
{
  key CompanyCode,
  key Supplier,
  key TransactType,
  key SpecialGLInd,
  key Clearing,
  key ClrngDoc,
  key Assignment,
  key FiscalYear,
  key DocumentNumber,
  key Item,
      _RSEG.PurchaseOrder,
      _RSEG.PurchaseOrderItem,            
      PostingDate,
      WBSElement,
      PaymentTerm,
      ReferenceDocument,
      OrgDocumentNum,
      CurrencyCode,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      AmountInFuncCurcy,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      AdvancePaid,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      RetentionPayable
}
