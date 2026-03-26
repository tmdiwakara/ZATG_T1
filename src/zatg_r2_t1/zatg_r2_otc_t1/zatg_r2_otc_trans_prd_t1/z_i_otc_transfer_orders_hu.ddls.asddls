@EndUserText.label: 'Product Transfer Handling Unit'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_OTC_TRANSFER_ORDER_HU'
define custom entity Z_I_OTC_TRANSFER_ORDERS_HU

{
  key StoreID                       : werks_d;
  key ProductTransferID             : abap.char(32);
  key OrderID                       : abap.char(10);
  key ProductTransferHandlingUnitID : abap.int4;

      HandlingUnitExternalID        : abap.char(20);
      ProcessingState               : abap.char(2);
      ItemCount                     : abap.dec(10,1);
      ChangedAt                     : timestamp;

      @ObjectModel.sort.enabled: false
      @ObjectModel.filter.enabled: false
      _TransferOrder : association to parent Z_R_OTC_TRANSFER_ORDERS on  $projection.StoreID           = _TransferOrder.StoreID
                                                                     and $projection.ProductTransferID = _TransferOrder.ProductTransferID
                                                                     and $projection.OrderID           = _TransferOrder.OrderID;
}
