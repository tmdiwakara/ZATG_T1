/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_SUPPLIER_SOA_L1--------------------------*
*CDS Description : Associate EKKN----------------------------*
*------------------------------------------------------------*
*Created---------- | ----Date----|Change#/Transport ---------*
*Asiri M (TM6535)  |  20250620  | DS4K901930 ----------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Associate view to'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RTR_SUPPLIER_SOA_L12
  as select from Z_I_RTR_SUPPLIER_SOA_L11
  association [0..1] to Z_I_PURDOCACCTASSINMENT as _PODoc on  $projection.PurchaseOrder     = _PODoc.PurchasingDocument
                                                          and $projection.PurchaseOrderItem = _PODoc.PurchasingDocumentItem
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
      PurchaseOrder,
      PurchaseOrderItem,
      PostingDate,  
      WBSElement as WBSbsik,    
      _PODoc.WBSElement as WBSekkn,
      case when SpecialGLInd = 'A' then WBSElement else _PODoc.WBSElement end as WBSElement,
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
