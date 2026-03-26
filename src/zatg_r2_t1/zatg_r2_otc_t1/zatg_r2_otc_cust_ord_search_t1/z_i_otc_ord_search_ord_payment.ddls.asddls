/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_ORD_SEARCH_ORD_PAYMENT---------------------------------*
*CDS Description : Payment details for order search------------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251217     | DS4K908437       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Payment details for order search'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_ORD_SEARCH_ORD_PAYMENT
  as select from Z_R_OTC_ORDER_PAYMENT as OrderPayment
{
  key OrderPayment.SalesOrder                             as SalesDocument,
  key OrderPayment.PaymentType,
      cast(sum(OrderPayment.Amount) as abap.dec( 15, 2 )) as Amount
}
where
  OrderPayment.TranscnType = 'CREATE'
group by
  OrderPayment.SalesOrder,
  OrderPayment.PaymentType
