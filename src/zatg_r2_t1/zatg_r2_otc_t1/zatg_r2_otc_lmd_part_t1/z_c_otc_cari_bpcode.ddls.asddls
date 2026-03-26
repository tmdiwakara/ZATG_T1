@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Carrier BP code'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #L,
    dataClass: #TRANSACTIONAL
}
define root view entity Z_C_OTC_CARI_BPCODE 
 provider contract transactional_query
 as projection on Z_R_OTC_CARI_BPCODE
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
