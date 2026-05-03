@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'User Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel: {
    usageType:{
        serviceQuality: #C,
        sizeCategory: #L,
        dataClass: #MASTER
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'UserID'
}
@Search.searchable: true
define view entity Z_I_USERVH
  as select from I_User
  association [1] to I_AddressPersonName as _Person on $projection.AddressPersonID = _Person.AddressPersonID
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
  key UserID,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #MEDIUM
      _Person.PersonFullName,
      @UI.hidden: true
      AddressPersonID
}
