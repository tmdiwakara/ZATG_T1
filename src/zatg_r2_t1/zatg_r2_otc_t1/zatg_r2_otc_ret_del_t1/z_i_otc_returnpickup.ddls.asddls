/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_RETURNPICKUP-----------------------------------------*
*CDS Description : Maintian Return Pickup---------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Sandaruwan Herath (TM6653)         |  20251003     | DS4K902348
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Return Pickup'
@AccessControl.authorizationCheck: #CHECK
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define view entity Z_I_OTC_RETURNPICKUP
  as select from zotcreturnpickup
  association to parent Z_R_OTC_RETURNPICKUP_S as _ReturnPickupAll on $projection.SingletonID = _ReturnPickupAll.SingletonID
{
  key deliverytype as Deliverytype,
  key merchantcode as Merchantcode,
  key cbjnumber as Cbjnumber,
  key pickupindicator as Pickupindicator,
  senttofe as Senttofe,
  @Semantics.user.createdBy: true
  created_by as CreatedBy,
  @Semantics.systemDateTime.createdAt: true
  created_at as CreatedAt,
  @Semantics.user.localInstanceLastChangedBy: true
  last_changed_by as LastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  last_changed_at as LastChangedAt,
  1 as SingletonID,
  _ReturnPickupAll
  
}
