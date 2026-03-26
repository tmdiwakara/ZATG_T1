@EndUserText.label: 'Confirm Work Order Task'
define abstract entity Z_I_EWM_CONFIRM_WT
{
      SourceHu                  : abap.char(20);
      DestinationHu             : abap.char(20);
      PlannedHu                 : abap.char(20);
      PickHu                    : abap.char(20);
      WarehouseOrderStatus      : /scwm/de_whostat;
      TaskNumber                : abap.numc(12);
      DestinationStorageSection : /scwm/ltap_nlber;
      DestinationStorageType    : /scwm/ltap_nltyp;
      ActivityArea              : /scwm/de_aarea;
      StorageType               : /scwm/lgtyp;
      StorageBin                : /scwm/lgpla;
      DestinationBin            : /scwm/lgpla;
      Product                   : matnr;
      ProductName               : maktx;
      Upc                       : ean11;
      PackMaterial              : matnr;
      ExceptionCode             : abap.char(4);
      @Semantics.quantity.unitOfMeasure: 'UOM'
      Quantity                  : /scwm/ltap_vsola;
      Uom                       : /scwm/de_aunit;
}
