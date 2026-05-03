/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_MDA_TESTINGBODYVH      ----------------------------------*
*CDS Description : Value Help Testing Body      -------------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250628     | DS4K901770       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help Testing Body'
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
define view entity Z_I_MDA_TESTINGBODYVH
  as select from Z_R_MDA_PROD_REG
{
      @Search:{
          defaultSearchElement: true,
          fuzzinessThreshold: 0.8,
          ranking: #HIGH
      }
      @EndUserText.label: 'Testing Body'
  key TestingBody
}
where
      TestingBody is not null
  and TestingBody is not initial
group by
  TestingBody
