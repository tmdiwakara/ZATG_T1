@EndUserText.label: 'Picking App Screen2 F4 WT List'
define root abstract entity Z_I_EWM_SCREEN3_F1_DETAILS

{
  key WarehouseNumber : abap.char(4);
  key WarehouseOrder  : abap.numc(10);

      _WoOrdim        : composition [1] of z_i_ewm_screen3_f1_ordim_cnf;
}
