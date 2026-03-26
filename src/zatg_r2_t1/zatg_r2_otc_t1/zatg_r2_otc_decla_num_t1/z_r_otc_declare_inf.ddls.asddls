@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for Declaration information'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #D
@ObjectModel.usageType.dataClass: #MIXED
@ObjectModel.usageType.sizeCategory: #L
define root view entity Z_R_OTC_DECLARE_INF as select from Z_I_DECLARE_INF
{
    key Delivery,
    key PartnerCode,
    key EcomorgCode,
    key CipherMsg,
    EcomOrderNo,    
    InvoiceNo,
    ResponseTy,
    DeclareNo,
    RequestNo,
    DecVersion,
    DecDatest,
    DecStatus,
    TranscType,
    JobScheduled
}
