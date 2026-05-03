@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for country text'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType:{
        serviceQuality: #C,
        sizeCategory: #L,
        dataClass: #MIXED
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'Country'
}
@Search.searchable: true
define view entity Z_I_REFX_CountryTextVH
   as select from I_CountryText
{
      @Search:{
      defaultSearchElement: true,
      fuzzinessThreshold: 0.8,
      ranking: #HIGH
      }
    key Country,
    CountryShortName

}
where Language = $session.system_language
