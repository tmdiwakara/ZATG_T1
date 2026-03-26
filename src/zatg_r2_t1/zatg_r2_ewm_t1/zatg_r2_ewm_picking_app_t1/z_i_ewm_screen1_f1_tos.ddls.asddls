@EndUserText.label: 'Transfer Orders Aggregated Data'
define abstract entity Z_I_EWM_SCREEN1_F1_TOS

{
    key WarehouseNumber : abap.char(4);
    key WarehouseOrder  : abap.numc(10);
    
      Count_open_tos  : abap.int4(10);

      @Semantics.quantity.unitOfMeasure: 'wt_uom_open_tos'
      wt_open_tos     : abap.quan(15,3);

      wt_uom_open_tos : abap.unit(3);

      @Semantics.quantity.unitOfMeasure: 'vl_uom_open_tos'
      vl_open_tos     : abap.quan(15,3);

      vl_uom_open_tos : abap.unit(3);
      count_conf_tos  : abap.int4(10);

      @Semantics.quantity.unitOfMeasure: 'wt_uom_conf_tos'
      wt_conf_tos     : abap.quan(15,3);

      wt_uom_conf_tos : abap.unit(3);

      @Semantics.quantity.unitOfMeasure: 'vl_uom_conf_tos'
      vl_conf_tos     : abap.quan(15,3);

      vl_uom_conf_tos : abap.unit(3);
      wt_open_tos_dis : abap.char(255);
      vl_open_tos_dis : abap.char(255);
      wt_conf_tos_dis : abap.char(255);
      vl_conf_tos_dis : abap.char(255);
      
      _Screen1Details : association to parent z_i_ewm_screen1_f1_details
                        on $projection.warehousenumber = _Screen1Details.warehousenumber
                        and $projection.warehouseorder = _Screen1Details.warehouseorder;
}
