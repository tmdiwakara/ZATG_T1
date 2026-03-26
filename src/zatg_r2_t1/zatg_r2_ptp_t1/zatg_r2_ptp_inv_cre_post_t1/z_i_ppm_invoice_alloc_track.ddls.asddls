@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RTR: Cross-Company Invoice Allocation Postings'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity z_i_ppm_invoice_alloc_track
  as select from zrtr_alloc_post
{
  key bvorg as BusinessTransaction,
      bukrs_sender as SenderCompanyCode,
      belnr_sender as SenderDocumentNumber,
      bukrs_receiver as ReceiverCompanyCode,
      created_by as CreatedBy,
      created_at as CreatedAt,
      last_changed_by as LastChangedBy,
      last_changed_at as LastChangedAt,
      local_last_changed_at as LocalLastChangedAt
}
