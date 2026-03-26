@EndUserText.label: 'Confirm Work Order Task'
define abstract entity Z_I_EWM_SCREEN2_CONFIRM_WT

{
  key WarehouseNumber           : abap.char(4);
  key WarehouseOrder            : abap.numc(10);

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

      @Semantics.quantity.unitOfMeasure: 'UOM'
      Quantity                  : /scwm/ltap_vsola;

      Uom                       : /scwm/de_aunit;

      _Screen2F4Details         : association to parent z_i_ewm_screen2_f4_wt_list on
                                      $projection.warehousenumber = _Screen2F4Details.warehousenumber
                                  and $projection.warehouseorder  = _Screen2F4Details.warehouseorder;
}
