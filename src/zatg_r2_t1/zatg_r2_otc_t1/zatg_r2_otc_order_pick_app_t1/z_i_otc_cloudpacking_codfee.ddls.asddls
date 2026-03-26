/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_CLOUDPACKING_ORDTOTAL----------------------------------*
*CDS Description : COD Fee for Cloud Packing App---------------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'COD Fee for Cloud Packing App'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_CLOUDPACKING_CODFEE
  as select from Z_I_OTC_CLOUDPACKING_ITEMTOTAL as ItemTotal
{
  key ItemTotal.SalesDocument,
  key ItemTotal.DeliveryDocument,
      sum(ItemTotal.TotalConditionRateValue) as TotalConditionRateValue
}
where
  (
       ItemTotal.SalesDocumentType = 'ZE02'
    or ItemTotal.SalesDocumentType = 'ZE03'
    or ItemTotal.SalesDocumentType = 'ZE04'
    or ItemTotal.SalesDocumentType = 'ZE05'
  )
  and  ItemTotal.Material          = '400100004'
group by
  ItemTotal.SalesDocument,
  ItemTotal.DeliveryDocument,
  TransactionCurrency
