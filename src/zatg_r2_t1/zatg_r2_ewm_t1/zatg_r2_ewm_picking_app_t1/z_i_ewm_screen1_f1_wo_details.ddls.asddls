@EndUserText.label: 'Warehouse Order Details'
define abstract entity Z_I_EWM_SCREEN1_F1_WO_Details

{
  key WarehouseNumber : abap.char(4);
  key WarehouseOrder  : abap.numc(10);

      wcr            : /scwm/de_wcr;
      hdr_procty     : /scwm/de_head_procty;
      queue          : /scwm/de_queue;
      wave           : abap.numc(10);
      status         : /scwm/de_whostat;
      areawho        : /scwm/de_whoaa;
      created_by     : /scwm/de_creator;
      created_date   : abap.dats(8);
      created_time   : abap.tims(6);
      processor      : abap.char(12);
      rsrc           : /scwm/de_rsrc;
      started_date   : abap.dats(8);
      started_time   :abap.tims(6);
      ls_date        : abap.dats(8);
      ls_time        : abap.tims(6);
      changed_by     : /scwm/de_editor;
      changed_date   : abap.dats(8);
      changed_time   : abap.tims(6);
      confirmed_by   : abap.char(12);
      confirmed_date : abap.dats(8);
      confirmed_time : abap.tims(6);

      @Semantics.quantity.unitOfMeasure: 'unit_t'
      plandura       : /scwm/de_whoplandura;

      @Semantics.quantity.unitOfMeasure: 'unit_t'
      actdura        : abap.quan(15,3);

      unit_t         : abap.unit(3);
      topwhoid       : abap.numc(10);
      refwhoid       : abap.numc(10);
      flginv         : /scwm/de_flginv;
      flgwho         : /scwm/de_flgwho;
      flgto          : /scwm/de_flgto;
      whologno       : /scwm/de_whologno;
      count_to       : abap.int4(10);

      @Semantics.quantity.unitOfMeasure: 'unit_w'
      sum_weight     :abap.quan(15,3);

      unit_w         : /scwm/de_wgt_uom;

      @Semantics.quantity.unitOfMeasure: 'unit_v'
      sum_volum      : abap.quan(15,3);

      unit_v         : /scwm/de_vol_uom;

      @Semantics.quantity.unitOfMeasure: 'unit_rt'
      sum_reachtime  : abap.quan(15,3);

      unit_rt        : /scwm/lvs_zeiei;
      pick_comp_date : abap.dats(8);
      pick_comp_time : abap.tims(6);
      wave_type      : /scwm/de_wavetype;
      splitwhoid     : abap.numc(10);
      flgsplit       : /scwm/de_whosplit;
      hazmat         : /scwm/de_hazmat_wo;
      sum_weight_dis : abap.char(255);
      sum_volum_dis  : abap.char(255);
      sumphu         : abap.numc(3);

      _Screen1Details : association to parent Z_I_EWM_SCREEN1_F1_DETAILS
                        on  $projection.WarehouseNumber = _Screen1Details.WarehouseNumber
                        and $projection.WarehouseOrder  = _Screen1Details.WarehouseOrder;
}
