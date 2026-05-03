@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Calculate the Total Qty with selling Price'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_OUTBDEL_TOTAL_PRICE
 as select distinct from Z_I_OTC_DELITEM_HSCODE_CUNTRY 
{
    key DeliveryDocument,
    sum(LineItemSellingPrice) as TotalSellingPrice
}
group by
    DeliveryDocument


