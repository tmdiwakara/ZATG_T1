@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for Carrier BP code'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_CARI_BPCODE as select from Z_I_OTC_CARI_BPCODE
{
    key SlNo,
    key CarrierCode,
    Carrier,
    BpCode,
    Createdby,
    Createdat,
    Lastchangedby,
    Lastchangedat
}
