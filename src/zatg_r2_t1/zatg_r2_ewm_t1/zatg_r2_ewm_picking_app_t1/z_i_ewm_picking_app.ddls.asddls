@EndUserText.label: 'Picking Application View'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_EWM_PICKING_APP_GET'
define root custom entity Z_I_EWM_PICKING_APP
{
  key WarehouseNumber           : /scwm/lgnum;
  key WarehouseOrder            : abap.char(10);

      QueueName                 : /scwm/de_queue;
      PickingQuided             : abap.char(1);
      SourceHu                  : abap.char(20);
      DestinationHu             : abap.char(20);
      PlannedHu                 : abap.char(20);
      PickHu                    : abap.char(20);
      WarehouseOrderStatus      : /scwm/de_whostat;
      TaskNumberr               : abap.numc(12);
      DestinationStorageSection : /scwm/ltap_nlber;
      DestinationStorageType    : /scwm/ltap_nltyp;
      ActivityArea              : /scwm/de_aarea;
      StorageType               : /scwm/lgtyp;
      StorageBin                : /scwm/lgpla;
      DestinationBin            : /scwm/lgpla;
      WarehouseOrderUUID        : /scwm/de_who_id;
      ProductUUID               : /scwm/de_who_id;
      Product                   : matnr;
      ProductName               : maktx;
      Upc                       : ean11;
      PackMaterial              : matnr;
      @Semantics.quantity.unitOfMeasure: 'UOM'
      Quantity                  : /scwm/ltap_vsola;
      Uom                       : /scwm/de_aunit;
}
