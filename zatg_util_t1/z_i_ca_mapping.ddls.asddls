@EndUserText.label: 'ATG   Mapping Table V2'
@AccessControl.authorizationCheck: #CHECK
@ObjectModel.usageType: {
    serviceQuality: #A,
    sizeCategory: #XL,
    dataClass: #TRANSACTIONAL
}
define view entity Z_I_CA_MAPPING
  as select from zca_mappingtab
  association to parent Z_I_CA_MAPPING_S as _MappingS on $projection.SingletonID = _MappingS.SingletonID
{
  key boundaryapp       as Boundaryapp,
  key businessobject    as Businessobject,
  key prop_seq          as PropSeqNo,
      boundaryappkey1   as Boundaryappkey1,
      boundaryappvalue1 as Boundaryappvalue1,
      sapkey1           as Sapkey1,
      sapvalue1         as Sapvalue1,
      boundaryappkey2   as Boundaryappkey2,
      boundaryappvalue2 as Boundaryappvalue2,
      sapkey2           as Sapkey2,
      sapvalue2         as Sapvalue2,
      boundaryappkey3   as Boundaryappkey3,
      boundaryappvalue3 as Boundaryappvalue3,
      sapkey3           as Sapkey3,
      sapvalue3         as Sapvalue3,
      boundaryappkey4   as Boundaryappkey4,
      boundaryappvalue4 as Boundaryappvalue4,
      sapkey4           as Sapkey4,
      sapvalue4         as Sapvalue4,
      boundaryappkey5   as Boundaryappkey5,
      boundaryappvalue5 as Boundaryappvalue5,
      sapkey5           as Sapkey5,
      sapvalue5         as Sapvalue5,
      @Semantics.user.createdBy: true
      createdby         as Createdby,
      @Semantics.systemDateTime.createdAt: true
      createdat         as Createdat,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby     as Lastchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      lastchangedat     as Lastchangedat,
      1                 as SingletonID,
      _MappingS

}
