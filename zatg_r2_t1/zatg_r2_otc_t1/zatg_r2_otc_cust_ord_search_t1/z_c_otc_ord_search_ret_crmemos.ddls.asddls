/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_C_OTC_ORD_SEARCH_RET_CRMEMOS---------------------------------*
*CDS Description : Consumption view for return credit memos----------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251217     | DS4K908437       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for return credit memos'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #L,
    dataClass: #MIXED
}
define view entity Z_C_OTC_ORD_SEARCH_RET_CRMEMOS
  as projection on Z_I_OTC_ORD_SEARCH_RET_CRMEMOS
{
  key      SalesDocument,
  key      SalesDocumentItem,
           CustomerReturn,
           CustomerReturnItem,
           PurchaseOrderByCustomer,
           SalesDocumentPurchaseOrder,
           CreditMemo,
           CreationDate,
           CreationTime,
           Product,
           ProductDescription,
           BillingQuantityUnit,
           @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
           BillingQuantity,
           TransactionCurrency,
           @Semantics.amount.currencyCode: 'TransactionCurrency'
           NetAmount,
           @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_OTC_ORD_SEARCH_RET_CRMEMOS'
  virtual  s3_url : abap.char(255),

           _OrderHeader : redirected to parent Z_C_OTC_ORD_SEARCH
}
