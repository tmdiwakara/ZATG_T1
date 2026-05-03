@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Jimmy mand.field'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_C_MDA_JIMMY_MFLD
  provider contract transactional_query
  as projection on Z_R_MDA_JIMMY_MFLD
{
  key FieldName,
      Mandatory,
      LabelID
}
