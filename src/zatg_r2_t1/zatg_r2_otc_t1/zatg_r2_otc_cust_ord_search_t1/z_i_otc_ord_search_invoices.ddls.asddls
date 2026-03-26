/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_ORD_SEARCH_INVOICES------------------------------------*
*CDS Description : Invoice details for order search------------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251217     | DS4K908437       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Invoice details for order search'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_ORD_SEARCH_INVOICES
  as select from I_SalesDocumentItem   as SalesDocumentItem
    inner join   I_SalesDocument       as SalesDocument   on SalesDocumentItem.SalesDocument = SalesDocument.SalesDocument
    inner join   Z_R_OTC_ORDER_PAYMENT as OrderPayment    on  SalesDocument.SalesDocument = OrderPayment.SalesOrder
                                                          and OrderPayment.TranscnType    = 'CREATE'
    inner join   I_BillingDocument     as BillingDocument on BillingDocument.BillingDocument = OrderPayment.FiDocnumber

  association [0..*] to I_BillingDocumentItem as _BillingDocumentItems on BillingDocument.BillingDocument = _BillingDocumentItems.BillingDocument
{
  key SalesDocumentItem.SalesDocument,
  key SalesDocumentItem.SalesDocumentItem,
      OrderPayment.FiDocnumber                 as InvoiceNumber,
      OrderPayment.CancellationID,
      SalesDocument.PurchaseOrderByCustomer,
      BillingDocument.CreationDate,
      BillingDocument.CreationTime,
      _BillingDocumentItems.Product,
      SalesDocumentItem.Material               as OrderProduct,
      SalesDocumentItem.ZZ1_MATDESCRIPTION_SDI as ProductDescription,
      OrderPayment.TaxDocUrl                   as S3_URL
}
