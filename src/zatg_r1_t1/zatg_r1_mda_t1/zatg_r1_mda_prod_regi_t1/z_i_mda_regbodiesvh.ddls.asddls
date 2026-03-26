/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_MDA_REGBODIESVH      ------------------------------------*
*CDS Description : GCC Countries Value Help     -------------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250628     | DS4K901770       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Registration Body Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType:{
        serviceQuality: #B,
        sizeCategory: #S,
        dataClass: #MASTER
    },
    dataCategory: #VALUE_HELP
}
@Search.searchable: true

define view entity Z_I_MDA_REGBODIESVH
  as select from Z_I_MDA_REGBODIES
{
      @Search:{
          defaultSearchElement: true,
          fuzzinessThreshold: 0.8,
          ranking: #HIGH
      }
      @EndUserText.label: 'Registration Body'
  key RegistrationBody,
      @EndUserText.label: 'Country'
  key Country,
      @EndUserText.label: 'Description'
      Description
}
