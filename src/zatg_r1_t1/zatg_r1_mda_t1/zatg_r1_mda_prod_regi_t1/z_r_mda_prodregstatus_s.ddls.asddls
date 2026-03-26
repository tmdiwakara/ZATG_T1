/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_R_MDA_PRODREGSTATUS_S    ----------------------------------*
*CDS Description : Product Registration Statuses Singleton Root View-----*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250227     | DS4K901770       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Product Registration Statuses Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_MDA_PRODREGSTATUS_S
  as select from    I_Language
    left outer join zprodregstatus on 0 = 0
  composition [0..*] of Z_I_MDA_PRODREGSTATUS as _ProdRegStatus
{
  key 1                                          as SingletonID,
      _ProdRegStatus,
      max( zprodregstatus.locallastchangedat )   as LastChangedAtMax,
      cast( '' as sxco_transport)                as TransportRequestID,
      cast( 'X' as abap_boolean preserving type) as HideTransport

}
where
  I_Language.Language = $session.system_language
