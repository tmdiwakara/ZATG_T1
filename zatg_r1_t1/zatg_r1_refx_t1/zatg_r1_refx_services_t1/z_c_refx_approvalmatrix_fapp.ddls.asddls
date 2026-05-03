@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Approval Matrix Fiori App'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true
define root view entity Z_C_REFX_APPROVALMATRIX_FAPP
  provider contract transactional_query
  as projection on Z_R_REFX_APPROVALMATRIX_FAPP
{
  key Bukrs,
  key ContractType,
  key Condtype,
  key ApprLevel,
      LimitMin,
      LimitMax,
      Localcurr,
      User1,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt
}
