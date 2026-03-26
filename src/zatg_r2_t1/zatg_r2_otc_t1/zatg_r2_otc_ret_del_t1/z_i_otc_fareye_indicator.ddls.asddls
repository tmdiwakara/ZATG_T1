/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_OTC_FAREYE_INDICATOR   ----------------------*
*CDS Description : FAREY Indicator     ----------------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Sandaruwan Herath (TM6653)  |  20251003  | DS4K902348-------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FAREYE Indicator'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_FAREYE_INDICATOR
  as select distinct from Z_I_OTC_RET_PICKDETAILS as pickD
    inner join   Z_I_OTC_RETPICKUP       as picup on  pickD.DeliveryDocumentType = picup.Deliverytype
                                                  and pickD.CBJNo                = picup.Cbjnumber
                                                  and pickD.PickUpTask           = picup.Pickupindicator
{
  pickD.DeliveryDocument,
  picup.Deliverytype    as DeliveryDocumentType,
  picup.Senttofe as FarEyeInd
}
