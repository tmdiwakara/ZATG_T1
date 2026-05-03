@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Mapping Values Sync Payload to IS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
//Boundaryappkey1
define view entity Z_I_CA_MAPPING_SYNC_VALUES
  as select from Z_I_CA_MAPPING
{
  key 'S4'              as FromSystem,
  key Boundaryapp       as ToSystem,
  key Sapkey1           as FromAgency,
  key Boundaryappkey1   as ToAgency,
      Sapvalue1         as FromValue,
      Boundaryappvalue1 as ToValue
}
where
      Boundaryappkey1 is not initial
  and Sapkey1         is not initial

//Boundaryappkey2
union select from Z_I_CA_MAPPING
{
  key 'S4'              as FromSystem,
  key Boundaryapp       as ToSystem,
  key Sapkey2           as FromAgency,
  key Boundaryappkey2   as ToAgency,
      Sapvalue2         as FromValue,
      Boundaryappvalue2 as ToValue
}
where
      Boundaryappkey2 is not initial
  and Sapkey2         is not initial

//Boundaryappkey3
union select from Z_I_CA_MAPPING
{
  key 'S4'              as FromSystem,
  key Boundaryapp       as ToSystem,
  key Sapkey3           as FromAgency,
  key Boundaryappkey3   as ToAgency,
      Sapvalue3         as FromValue,
      Boundaryappvalue3 as ToValue
}
where
      Boundaryappkey3 is not initial
  and Sapkey3         is not initial

//Boundaryappkey4
union select from Z_I_CA_MAPPING
{
  key 'S4'              as FromSystem,
  key Boundaryapp       as ToSystem,
  key Sapkey4           as FromAgency,
  key Boundaryappkey4   as ToAgency,
      Sapvalue4         as FromValue,
      Boundaryappvalue4 as ToValue
}
where
      Boundaryappkey4 is not initial
  and Sapkey4         is not initial

//Boundaryappkey5
union select from Z_I_CA_MAPPING
{
  key 'S4'              as FromSystem,
  key Boundaryapp       as ToSystem,
  key Sapkey5           as FromAgency,
  key Boundaryappkey5   as ToAgency,
      Sapvalue5         as FromValue,
      Boundaryappvalue5 as ToValue
}
where
      Boundaryappkey5 is not initial
  and Sapkey5         is not initial
