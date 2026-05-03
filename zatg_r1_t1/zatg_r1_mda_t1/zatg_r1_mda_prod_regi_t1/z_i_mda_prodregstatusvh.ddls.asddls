/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_MDA_PRODREGSTATUSVH  ------------------------------------*
*CDS Description :Registration Statuses  VH              --- ------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250630     | DS4K901770       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@EndUserText.label: 'Registration Statuses  VH'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel:{
    usageType:{
        serviceQuality: #A,
        sizeCategory: #S,
        dataClass: #MASTER
    },
    dataCategory: #VALUE_HELP
}
@Search.searchable: true

define view entity Z_I_MDA_PRODREGSTATUSVH
  as select from Z_I_MDA_PRODREGSTATUS
{
      @Search:{
          defaultSearchElement: true,
          fuzzinessThreshold: 0.8,
          ranking: #HIGH
      }
  key Regstatus,
      Description
}
