@EndUserText.label: 'RF Serial Number Creation'
define abstract entity Z_I_EWM_SCREEN2_F12_SERNR

{
  key WarehouseNumber      : abap.char(4);
  key WarehouseOrder       : abap.numc(10);

      tanum   : abap.numc(12);
      serid   : abap.char(30);
      seqno   : abap.numc(5);
      pointer : abap.char(1);
      lscheck : abap.char(1);
      uii     : abap.char(72);

      _Screen2F12Screen    : association to parent  z_i_ewm_screen2_f12_serail
                              on  $projection.warehousenumber = _Screen2F12Screen.warehousenumber
                             and $projection.warehouseorder   = _Screen2F12Screen.warehouseorder;
}
