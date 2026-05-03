/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_MDA_COSTNTBODYVH    -------------------------------------*
*CDS Description :Cost Category VH   ------------------------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250625     | DS4K901770       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cost Notifying Body VH'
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
define view entity Z_I_MDA_COSTNTBODYVH
  as select from Z_R_MDA_PRODCOST
{
      @Search:{
          defaultSearchElement: true,
          fuzzinessThreshold: 0.8,
          ranking: #HIGH
      }
      @EndUserText.label: 'Notifying Body'
  key NotifyingBody
}
group by
  NotifyingBody
