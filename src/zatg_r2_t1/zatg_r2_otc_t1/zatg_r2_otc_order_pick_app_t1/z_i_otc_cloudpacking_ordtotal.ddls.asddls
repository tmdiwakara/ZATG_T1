/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_CLOUDPACKING_ORDTOTAL----------------------------------*
*CDS Description : Order Total for Cloud Packing App-----------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Order Total for Cloud Packing App'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_CLOUDPACKING_ORDTOTAL
  as select from Z_I_OTC_CLOUDPACKING_ITEMTOTAL as ItemTotal
{
  key ItemTotal.SalesDocument,
  key ItemTotal.DeliveryDocument,
  key TransactionCurrency,
      sum(ItemTotal.TotalConditionRateValue) as TotalConditionRateValue,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      sum(ItemTotal.TotalConditionAmount)    as TotalConditionAmount
}
group by
  ItemTotal.SalesDocument,
  ItemTotal.DeliveryDocument,
  TransactionCurrency
