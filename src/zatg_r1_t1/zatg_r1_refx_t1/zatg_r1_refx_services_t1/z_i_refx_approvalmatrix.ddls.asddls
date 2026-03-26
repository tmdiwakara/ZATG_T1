@EndUserText.label: 'Approval Matrix'
@AccessControl.authorizationCheck: #CHECK
define view entity Z_I_REFX_APPROVALMATRIX
  as select from zre_serv_wf
  association to parent Z_R_REFX_APPROVALMATRIX_S as _ApprovalMatrixAll on $projection.SingletonID = _ApprovalMatrixAll.SingletonID
{
  key bukrs           as Bukrs,
  key contract_type   as ContractType,
  key condtype        as Condtype,
  key appr_level      as ApprLevel,
      @Semantics.amount.currencyCode: 'Localcurr'
      limit_min       as LimitMin,
      @Semantics.amount.currencyCode: 'Localcurr'
      limit_max       as LimitMax,
      localcurr       as Localcurr,
      user1           as User1,
      created_by      as CreatedBy,
      created_at      as CreatedAt,
      last_changed_by as LastChangedBy,
      last_changed_at as LastChangedAt,
      1               as SingletonID,
      _ApprovalMatrixAll

}
