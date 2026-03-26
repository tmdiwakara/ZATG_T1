/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_CLOUDPACKING_COLAMT------------------------------------*
*CDS Description : Collectible Amount for Cloud Packing App----------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Collectible Amount for Cloud Packing App'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_CLOUDPACKING_COLAMT
  as select from    Z_R_OTC_ORDER_PAYMENT as InitialPayment
    left outer join Z_R_OTC_ORDER_PAYMENT as CancelledPayment on  InitialPayment.SalesOrder      = CancelledPayment.SalesOrder
                                                              and CancelledPayment.TranscnType   = 'CANCEL'
                                                              and (
                                                                 CancelledPayment.PaymentType    = 'COD'
                                                                 or CancelledPayment.PaymentType = 'CASHOD'
                                                               )
{
  key InitialPayment.SalesOrder,
  key InitialPayment.CurrencyCode,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(InitialPayment.Amount)   as InitialAmount,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(CancelledPayment.Amount) as CancelledAmount
}
where
       InitialPayment.TranscnType   = 'CREATE'
  and(
       InitialPayment.PaymentType = 'COD'
    or InitialPayment.PaymentType = 'CASHOD'
  )
group by
  InitialPayment.SalesOrder,
  InitialPayment.CurrencyCode
