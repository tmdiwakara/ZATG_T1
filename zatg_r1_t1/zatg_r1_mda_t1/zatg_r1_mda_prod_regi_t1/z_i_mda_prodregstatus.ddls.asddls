/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_MDA_PRODREGSTATUS     -----------------------------------*
*CDS Description :Product Registration Statuses          --- ------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250623     | DS4K901770       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Product Registration Statuses'
@AccessControl.authorizationCheck: #CHECK
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDA_PRODREGSTATUS
  as select from zprodregstatus
  association to parent Z_R_MDA_PRODREGSTATUS_S as _ProdRegStatusAll on $projection.SingletonID = _ProdRegStatusAll.SingletonID
{
  key regstatus          as Regstatus,
      description        as Description,
      @Semantics.user.createdBy: true
      createdby          as Createdby,
      @Semantics.systemDateTime.createdAt: true
      createdat          as Createdat,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby      as Lastchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      lastchangedat      as Lastchangedat,
      @Semantics.systemDateTime.lastChangedAt: true
      locallastchangedat as Locallastchangedat,
      1                  as SingletonID,
      _ProdRegStatusAll

}
