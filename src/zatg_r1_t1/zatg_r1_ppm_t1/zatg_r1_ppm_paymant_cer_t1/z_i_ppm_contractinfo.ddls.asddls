@AbapCatalog.sqlViewName: 'ZIPPMCONTRACTI'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Contract Information'
@Metadata.ignorePropagatedAnnotations: true
define view Z_I_PPM_ContractInfo
  as select from z_i_changedocumentitem

  association to z_i_changedocumentitem as _First on  $projection.PurchaseOrder        = _First.ChangeDocObject
                                                  and $projection.OriginalContract       = _First.ChangeDocument
                                                  and _First.ChangeDocDatabaseTableField = 'RLWRT'
  association to z_i_changedocumentitem as _Last  on  $projection.PurchaseOrder       = _Last.ChangeDocObject
                                                  and $projection.CurrentContract       = _Last.ChangeDocument
                                                  and _Last.ChangeDocDatabaseTableField = 'RLWRT'
{
  key ChangeDocObject     as PurchaseOrder,
      min(ChangeDocument) as OriginalContract,
      max(ChangeDocument) as CurrentContract,

      _First,
      _Last

}

where
  ChangeDocDatabaseTableField = 'RLWRT'
group by
  ChangeDocObject
