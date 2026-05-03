/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_MDA_GCCCOUNTRIESVH    -----------------------------------*
*CDS Description :GCC Countries Value Help   ----------------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250529     | DS4K901770       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'GCC Countries Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType:{
        serviceQuality: #A,
        sizeCategory: #S,
        dataClass: #MASTER
    },
    dataCategory: #VALUE_HELP
}
@Search.searchable: true

define view entity Z_I_MDA_GCCCOUNTRIESVH
  as select from Z_I_CA_PARAMETER
{
      @UI.hidden: true
  key RicefID,
      @UI.hidden: true
  key ActionCode,
      @UI.hidden: true
  key PropSeq,
      @Search:{
          defaultSearchElement: true,
          fuzzinessThreshold: 0.8,
          ranking: #HIGH
      }
      @EndUserText.label: 'Country'
      PropertyVal1 as Country
}
where
      RicefID    = 'MDA-E-E0012'
  and ActionCode = 'GCC_COUNTRY'
