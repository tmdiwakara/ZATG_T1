@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface view for user status update'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_I_CS01_USER_STATUS_UPD
  as select from I_ServiceDocument
{

  key ServiceDocument,
      cast('' as abap.char(5)) as UserStatus
}
