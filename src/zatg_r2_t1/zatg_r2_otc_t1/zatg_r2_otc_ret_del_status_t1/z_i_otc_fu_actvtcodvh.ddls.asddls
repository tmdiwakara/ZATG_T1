/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_FU_ACTVTCODVH               -------------------------*
*CDS Description : Value help for Follow-Up Activity Code----------------*
*------------------------------------------------------------------------*
*Created/Changed by   | ----Date------| Change#/Transport              --*
*Deepthi G (TM6701)   |  20250716     | DS4K903109                     --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for Follow-Up Activity Code'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'ReturnsFollowUpActivity'
}
@Search.searchable: true
define view entity Z_I_OTC_FU_ACTVTCODVH 
  as select from I_ReturnsFollowUpActivityText
{
    @Search:{
      defaultSearchElement: true,
      fuzzinessThreshold: 0.8,
      ranking: #HIGH
      }
    key ReturnsFollowUpActivity,
    key Language,
    ReturnsFollowUpActivityDesc,
    /* Associations */
    _FollowUpActivity,
    _Language
}
where Language = $session.system_language
