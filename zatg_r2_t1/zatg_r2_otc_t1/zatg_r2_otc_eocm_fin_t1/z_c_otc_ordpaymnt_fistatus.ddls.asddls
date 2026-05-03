@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FI Posting Status for the Payment Interface'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_OTC_ORDPAYMNT_FISTATUS as select distinct from Z_I_OTC_ORDPAYMNT
{
    key SalesOrder ,
    FidocpostStatus,
    FiPostingmsg,
    FiDocnumber
}
where FidocpostStatus = 'E'

