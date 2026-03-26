/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_MDA_PRODREGSTATUS_S   -----------------------------------*
*CDS Description :Maintain Product Registration Statuses Singleton   ----*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250528     | DS4K901770       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Maintain Product Registration Statuses S'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_MDA_PRODREGSTATUS_S
  provider contract transactional_query
  as projection on Z_R_MDA_PRODREGSTATUS_S
{
  key SingletonID,
      LastChangedAtMax,
      TransportRequestID,
      HideTransport,
      _ProdRegStatus : redirected to composition child Z_C_MDA_PRODREGSTATUS

}
