@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for PO & OBD'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define root view entity z_c_ptp_po_obd
  provider contract transactional_query
  as projection on z_r_ptp_po_obd as PurchaseOrders
{
  key PurchaseOrder,
      PurchasingProcessingStatus,
      InterfaceType,
//      Delivery,
      Plant,
      Name,
      City
}
