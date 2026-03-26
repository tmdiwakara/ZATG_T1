@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for Jimmy mandatory field'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_MDA_JIMMY_MFLD
  as select from Z_I_MDA_JIMMY_MFLD
{
  key FieldName,
      Mandatory,
      LabelID
}
