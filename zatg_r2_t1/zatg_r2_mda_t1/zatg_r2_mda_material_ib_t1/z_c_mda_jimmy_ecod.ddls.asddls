@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Jimmy error code'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_C_MDA_JIMMY_ecod 
provider contract transactional_query 
as projection on Z_R_MDA_JIMMY_ecod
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
