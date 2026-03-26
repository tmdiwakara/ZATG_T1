@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Mapping Sync Payload to IS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #XL,
    dataClass: #TRANSACTIONAL
}
//Boundaryappkey1
define view entity Z_I_CA_MAPPING_SYNC
  as select from Z_I_CA_MAPPING
  association [0..*] to Z_I_CA_MAPPING_SYNC_VALUES as _Values1 on  $projection.FromSystem = _Values1.FromSystem
                                                               and $projection.ToSystem   = _Values1.ToSystem
                                                               and $projection.FromAgency = _Values1.FromAgency
                                                               and $projection.ToAgency   = _Values1.ToAgency
{
  key 'S4'            as FromSystem,
  key Boundaryapp     as ToSystem,
  key Sapkey1         as FromAgency,
  key Boundaryappkey1 as ToAgency,

      _Values1        as Values
}
where
      Boundaryappkey1 is not initial
  and Sapkey1         is not initial
group by
  Boundaryapp,
  Boundaryappkey1,
  Sapkey1

// Boundaryappkey2
union select from Z_I_CA_MAPPING
association [0..*] to Z_I_CA_MAPPING_SYNC_VALUES as _Values1 on  $projection.FromSystem = _Values1.FromSystem
                                                             and $projection.ToSystem   = _Values1.ToSystem
                                                             and $projection.FromAgency = _Values1.FromAgency
                                                             and $projection.ToAgency   = _Values1.ToAgency
{
  key        'S4'            as FromSystem,
  key        Boundaryapp     as ToSystem,
  key        Sapkey2         as FromAgency,
  key        Boundaryappkey2 as ToAgency,

             _Values1        as Values
}
where
      Boundaryappkey2 is not initial
  and Sapkey2         is not initial
group by
  Boundaryapp,
  Boundaryappkey2,
  Sapkey2

//Boundaryappkey3
union select from Z_I_CA_MAPPING
association [0..*] to Z_I_CA_MAPPING_SYNC_VALUES as _Values1 on  $projection.FromSystem = _Values1.FromSystem
                                                             and $projection.ToSystem   = _Values1.ToSystem
                                                             and $projection.FromAgency = _Values1.FromAgency
                                                             and $projection.ToAgency   = _Values1.ToAgency
{
  key        'S4'            as FromSystem,
  key        Boundaryapp     as ToSystem,
  key        Sapkey3         as FromAgency,
  key        Boundaryappkey3 as ToAgency,

             _Values1        as Values
}
where
      Boundaryappkey3 is not initial
  and Sapkey3         is not initial
group by
  Boundaryapp,
  Boundaryappkey3,
  Sapkey3

//Boundaryappkey4
union select from Z_I_CA_MAPPING
association [0..*] to Z_I_CA_MAPPING_SYNC_VALUES as _Values1 on  $projection.FromSystem = _Values1.FromSystem
                                                             and $projection.ToSystem   = _Values1.ToSystem
                                                             and $projection.FromAgency = _Values1.FromAgency
                                                             and $projection.ToAgency   = _Values1.ToAgency
{
  key        'S4'            as FromSystem,
  key        Boundaryapp     as ToSystem,
  key        Sapkey4         as FromAgency,
  key        Boundaryappkey4 as ToAgency,

             _Values1        as Values
}
where
      Boundaryappkey4 is not initial
  and Sapkey4         is not initial
group by
  Boundaryapp,
  Boundaryappkey4,
  Sapkey4

//Boundaryappkey5
union select from Z_I_CA_MAPPING
association [0..*] to Z_I_CA_MAPPING_SYNC_VALUES as _Values1 on  $projection.FromSystem = _Values1.FromSystem
                                                             and $projection.ToSystem   = _Values1.ToSystem
                                                             and $projection.FromAgency = _Values1.FromAgency
                                                             and $projection.ToAgency   = _Values1.ToAgency
{
  key        'S4'            as FromSystem,
  key        Boundaryapp     as ToSystem,
  key        Sapkey5         as FromAgency,
  key        Boundaryappkey5 as ToAgency,

             _Values1        as Values
}
where
      Boundaryappkey5 is not initial
  and Sapkey5         is not initial
group by
  Boundaryapp,
  Boundaryappkey5,
  Sapkey5
