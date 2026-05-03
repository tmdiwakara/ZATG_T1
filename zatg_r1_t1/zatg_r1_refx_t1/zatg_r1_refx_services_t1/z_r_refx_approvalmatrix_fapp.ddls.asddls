@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Approval Matrix Fiori App'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_REFX_APPROVALMATRIX_FAPP
  as select from Z_I_REFX_APPROVALMATRIX
{
  key Bukrs,
  key ContractType,
  key Condtype,
  key ApprLevel,
      @Semantics.amount.currencyCode: 'Localcurr'
      LimitMin,
      @Semantics.amount.currencyCode: 'Localcurr'
      LimitMax,
      Localcurr,
      User1,
      @Semantics.user.createdBy: true
      CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      CreatedAt,
      @Semantics.user.lastChangedBy: true
      LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      LastChangedAt
}
