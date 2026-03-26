@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'External Concurrent stock update'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.sizeCategory: #M
define root view entity Z_R_OTC_EXTCONCSTOCK as select from Z_I_OTC_EXTCONCSTOCK
{
    key SKU    as SKU,
    key SOH    as SOH,
    key Vendor as Vendor,
    Article    as Article,
    Timestamp  as Timestamp
}
