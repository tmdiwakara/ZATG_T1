/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_R_OYC_CARRIERBP_S-----------------------------------------*
*CDS Description : Carrier BP Code SingleTon---------------------------*
*------------------------------------------------------------------------*
*Created/Changed by           | ----Date------| Change#/Transport--*
*Sandaruwan Herath (TM6653)   |  20250819     | DS4K902346 
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Carrier BP code Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_R_OYC_CARRIERBP_S
  as select from I_Language
    left outer join I_CstmBizConfignLastChgd on I_CstmBizConfignLastChgd.ViewEntityName = 'Z_I_OYC_CARRIERBP'
  composition [0..*] of Z_I_OYC_CARRIERBP as _CarrierBpCode
{
  key 1 as SingletonID,
  _CarrierBpCode,
  I_CstmBizConfignLastChgd.LastChangedDateTime as LastChangedAtMax,
  cast( '' as sxco_transport) as TransportRequestID,
  cast( 'X' as abap_boolean preserving type) as HideTransport
  
}
where I_Language.Language = $session.system_language
