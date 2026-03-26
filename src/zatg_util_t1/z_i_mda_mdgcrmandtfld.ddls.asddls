@EndUserText.label: 'MDG CR Mandatory fields'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define view entity Z_I_MDA_MdgCrMandtFld
  as select from ztmda_cr_mfld
  association to parent Z_I_MDA_MdgCrMandtFld_S as _MdgCrMandatoryFiAll on $projection.SingletonID = _MdgCrMandatoryFiAll.SingletonID
{
  key model              as Model,
  key crtype             as Crtype,
  key entity             as Entity,
  key field              as Field,
      field_desc         as FieldDesc,
      crstep             as Crstep,
      @Semantics.user.createdBy: true
      createdby          as Createdby,
      @Semantics.systemDateTime.createdAt: true
      createdat          as Createdat,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby      as Lastchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      lastchangedat      as Lastchangedat,
      @Semantics.systemDateTime.lastChangedAt: true
      locallastchangedat as Locallastchangedat,
      1                  as SingletonID,
      _MdgCrMandatoryFiAll

}
