@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for user'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDM_STOCKOWN_USER
  as select from Z_R_MDM_STOCKOWN
{
      @Search:{defaultSearchElement: true,
                                          fuzzinessThreshold: 0.8,
                                          ranking: #HIGH}
  key UserID
}
group by
  UserID;
