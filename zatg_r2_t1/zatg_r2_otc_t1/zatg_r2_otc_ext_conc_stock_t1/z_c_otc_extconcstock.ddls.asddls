@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'External Concurrent stock update'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_OTC_EXTCONCSTOCK 
provider contract transactional_query
as projection on Z_R_OTC_EXTCONCSTOCK
{
    key SKU,
    key SOH,
    key Vendor,
    Article,
    Timestamp
}
