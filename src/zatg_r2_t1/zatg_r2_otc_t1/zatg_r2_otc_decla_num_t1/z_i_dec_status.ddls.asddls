@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Declaration status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #B,
    sizeCategory: #M,
    dataClass: #MASTER
}
define view entity Z_I_DEC_STATUS as select from zotc_dec_status
{
    key dec_status as DecStatus,
    dec_name as DecName
}
