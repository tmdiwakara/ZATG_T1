@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Approval Matrix for Lease-in Contract'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_REFX_LEASECONTAPPRMATRX
  provider contract transactional_query
  as projection on Z_R_REFX_LEASECONTAPPRMATRX
{
  key CompanyCode,
      @ObjectModel.text.element: [ 'REContractTypeName' ]
  key ContractType,
  key Function,
  key ApprovalLevel,
      @ObjectModel.text.element: [ 'PersonFullName' ]
      Approver,
      Postion,
      REContractTypeName,
      PersonFullName,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt
}
