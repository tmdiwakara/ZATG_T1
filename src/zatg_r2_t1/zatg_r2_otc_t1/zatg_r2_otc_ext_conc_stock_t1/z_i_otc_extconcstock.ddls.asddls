@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'External Concurrent stock update'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_EXTCONCSTOCK as select from zotcextconcstock 
{
    key sku    as SKU,
    key soh    as SOH,
    key vendor as Vendor,
    article    as Article,
    timestamp  as Timestamp
}
