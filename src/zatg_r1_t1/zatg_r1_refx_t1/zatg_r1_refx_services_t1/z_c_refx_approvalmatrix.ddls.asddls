@EndUserText.label: 'Maintain Approval Matrix'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_REFX_APPROVALMATRIX
  as projection on Z_I_REFX_APPROVALMATRIX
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
      LastChangedAt,
      @Consumption.hidden: true
      SingletonID,
      _ApprovalMatrixAll : redirected to parent Z_C_REFX_APPROVALMATRIX_S

}
