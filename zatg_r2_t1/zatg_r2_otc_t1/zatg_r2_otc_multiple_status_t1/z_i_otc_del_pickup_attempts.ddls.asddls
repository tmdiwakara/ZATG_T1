/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_DEL_PICKUP_ATTEMPTS----------------------------------*
*CDS Description : Return Delivery Pickup Attempts        ---------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Yasitha Lokunarangoda (TM6875)     |  20251008     | DS4K905705       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Return Delivery Pickup Attempts'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity z_i_otc_del_pickup_attempts
  as select from z_i_otc_deliverystatus
{
  key Deliveryno,
      count(*) as AttemptCount
}
where
      DeliveryType = 'RETURN'
  and EventCode    = 'PAF'
group by
  Deliveryno
