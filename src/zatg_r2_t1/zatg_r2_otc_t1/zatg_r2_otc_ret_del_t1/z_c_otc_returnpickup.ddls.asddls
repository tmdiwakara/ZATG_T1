/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_OTC_RETURNPICKUP-----------------------------------------*
*CDS Description : Maintian Return Pickup---------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Sandaruwan Herath (TM6653)         |  20251003     | DS4K902348
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Maintain Return Pickup'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define view entity Z_C_OTC_RETURNPICKUP
  as projection on Z_I_OTC_RETURNPICKUP
{
  key Deliverytype,
  key Merchantcode,
  key Cbjnumber,
  key Pickupindicator,
  Senttofe,
  CreatedBy,
  CreatedAt,
  @Consumption.hidden: true
  LastChangedBy,
  @Consumption.hidden: true
  LastChangedAt,
  @Consumption.hidden: true
  SingletonID,
  _ReturnPickupAll : redirected to parent Z_C_OTC_RETURNPICKUP_S
  
}
