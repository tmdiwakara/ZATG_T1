@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RTR: Head Office Allocation Tracking'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_HEAD_ALLOC_POST
  as select from zrtr_al_inv_post
{
  key from_company    as SenderCompany,
  key to_company      as ReceiverCompany,
  key quarter         as Quarter,
  key fiscal_year     as FiscalYear,
      document        as SenderDocument,
      bvorg           as BusinessTransaction,
      createdon       as CreatedOn,
      createdby       as CreatedBy,
      last_changed_by as LastChangedBy,
      last_changed_at as LastChangedAt
}
