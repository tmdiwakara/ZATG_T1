@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for Jimmy eoor log'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_MDA_JIMMY_ecod
  as select from Z_I_MDA_JIMMY_ECODE
{
  key ErrorCode,
      Description,
      StagingTableField,
      Team,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt
}
