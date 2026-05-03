@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Declaration information'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L
define view entity Z_I_DECLARE_INF
  as select from zotc_declare_inf
{
  key delivery     as Delivery,
  key partner_code as PartnerCode,
  key ecomorg_code as EcomorgCode,
  key cipher_msg   as CipherMsg,
      ecom_orderno as EcomOrderNo,
      invoice_no   as InvoiceNo,
      response_ty  as ResponseTy,
      declare_no   as DeclareNo,
      request_no   as RequestNo,
      dec_version  as DecVersion,
      dec_datest   as DecDatest,
      dec_status   as DecStatus,
      transc_type  as TranscType,
      job_scheduled as JobScheduled,
      created_on   as createdon,
      created_by   as createdby,
      created_at   as createdat
}
