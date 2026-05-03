@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Approval Matrix for Lease-in Contract'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_REFX_LEASECONTAPPRMATRX
  as select from zre_leasein_wf
{
  key bukrs           as CompanyCode,
  key contract_type   as ContractType,
  key function        as Function,
  key appr_level      as ApprovalLevel,
      users           as Approver,
      zposition       as Postion,
      created_by      as CreatedBy,
      created_at      as CreatedAt,
      last_changed_by as LastChangedBy,
      last_changed_at as LastChangedAt
}
