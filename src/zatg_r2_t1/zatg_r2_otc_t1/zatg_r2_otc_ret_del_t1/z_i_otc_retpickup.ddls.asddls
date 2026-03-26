/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_OTC_RETPICKUP   -----------------------------*
*CDS Description : Ret pick data     ------------------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Sandaruwan Herath (TM6653)  |  20251003  | DS4K902348-------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Return Pickup data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_RETPICKUP as select from zotcreturnpickup
{
    key deliverytype as Deliverytype,
    key merchantcode as Merchantcode,
    key cbjnumber as Cbjnumber,
    key pickupindicator as Pickupindicator,
    senttofe as Senttofe
}
