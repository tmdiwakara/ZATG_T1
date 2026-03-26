/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_ORD_SEARCH_ORD_PAYMENT---------------------------------*
*CDS Description : Payment item details for order search-------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251217     | DS4K908437       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Payment item details for order search'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_ORD_SEARCH_ORD_PAYITM
  as select from Z_I_OTC_ORDER_PAY_ITEM as OrderPayItem
{
  key OrderPayItem.SalesOrder                                     as SalesDocument,
  key OrderPayItem.PaymentType,
  key OrderPayItem.CardType,
  key OrderPayItem.PaymentSeq,
  key OrderPayItem.TranscnFname                                   as FieldName,
      OrderPayItem.TranscnFval                                    as FieldValue,
      cast( OrderPayItem._PayHeader.Amount as abap.dec( 15, 2 ) ) as Amount
}
where
  OrderPayItem.TranscnType = 'CREATE'
