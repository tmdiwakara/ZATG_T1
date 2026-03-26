@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Mass stock ownership root - Material'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_MDM_STOCKOWN_MATNR
  as select from Z_I_MDM_STOCKOWN_MATNR

{
  key Material,
      ValidFrom
}
