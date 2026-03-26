/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_OYC_CARRIERBP_S-----------------------------------------*
*CDS Description :Maintian Carrier BP Code SingleTon---------------------------*
*------------------------------------------------------------------------*
*Created/Changed by           | ----Date------| Change#/Transport--*
*Sandaruwan Herath (TM6653)   |  20250819     | DS4K902346 
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Maintain Carrier BP code Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_OYC_CARRIERBP_S
  provider contract transactional_query
  as projection on Z_R_OYC_CARRIERBP_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _CarrierBpCode : redirected to composition child Z_C_OYC_CARRIERBP
  
}
