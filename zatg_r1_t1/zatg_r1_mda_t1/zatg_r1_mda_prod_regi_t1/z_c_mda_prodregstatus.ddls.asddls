/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_MDA_PRODREGSTATUS     -----------------------------------*
*CDS Description :Maintain Product Registration Statuses Singleton   ----*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250528     | DS4K901770       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Maintain Product Registration Statuses'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_MDA_PRODREGSTATUS
  as projection on Z_I_MDA_PRODREGSTATUS
{
  key Regstatus,
      Description,
      Createdby,
      Createdat,
      @Consumption.hidden: true
      Lastchangedby,
      @Consumption.hidden: true
      Lastchangedat,
      Locallastchangedat,
      @Consumption.hidden: true
      SingletonID,
      _ProdRegStatusAll : redirected to parent Z_C_MDA_PRODREGSTATUS_S

}
