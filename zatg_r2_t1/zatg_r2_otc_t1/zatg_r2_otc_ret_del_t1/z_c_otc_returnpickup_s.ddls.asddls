/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_OTC_RETURNPICKUP_S-----------------------------------------*
*CDS Description : Maintian Return Pickup Singleton---------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Sandaruwan Herath (TM6653)         |  20251003     | DS4K902348
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Maintain Return Pickup Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_RETURNPICKUP_S
  provider contract transactional_query
  as projection on Z_R_OTC_RETURNPICKUP_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _ReturnPickup : redirected to composition child Z_C_OTC_RETURNPICKUP
  
}
