@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Mass stock ownership consumption - Material'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_C_MDM_STOCKOWN_MATNR
  provider contract transactional_query
  as projection on Z_R_MDM_STOCKOWN_MATNR
{
  key Material,
      ValidFrom
}
