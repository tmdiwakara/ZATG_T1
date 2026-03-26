@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Pinnacle Purch Order'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_PTP_PinnaclePurchOrder as select from I_PurchaseOrderItemAPI01
{
    key PurchaseOrder,
    key PurchaseOrderItem
}
