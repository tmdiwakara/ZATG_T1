@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Approval Matrix for Lease-in Contract'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_REFX_LEASECONTAPPRMATRX
  as select from Z_I_REFX_LEASECONTAPPRMATRX
  association [0..1] to Z_I_REFX_LEASECONTTYPEVH as _ContractType on  $projection.ContractType = _ContractType.REContractType
                                                                  and _ContractType.Language   = $session.system_language
  association [0..1] to Z_I_USERVH               as _Approver     on  $projection.Approver = _Approver.UserID
{
  key CompanyCode,
  key ContractType,
  key Function,
  key cast(ApprovalLevel as char3) as ApprovalLevel,
      Approver,
      Postion,

      _ContractType.REContractTypeName,
      _Approver.PersonFullName,

      @Semantics.user.createdBy: true
      CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      CreatedAt,
      @Semantics.user.lastChangedBy: true
      LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      LastChangedAt,

      //Associations
      _ContractType,
      _Approver
}
