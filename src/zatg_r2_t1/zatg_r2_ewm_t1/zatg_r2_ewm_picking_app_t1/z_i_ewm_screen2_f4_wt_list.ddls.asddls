@EndUserText.label: 'Picking App Screen2 F4 WT List'
define root abstract entity Z_I_EWM_SCREEN2_F4_WT_LIST

{
  key WarehouseNumber : abap.char(4);
  key WarehouseOrder  : abap.numc(10);

      _WoDetails      : composition [1] of Z_I_EWM_SCREEN2_CONFIRM_WT;
      _WoOrdim        : composition [1] of z_i_ewm_screen2_f4_ordim_cnf;
      _WoOrdimtt      : composition [0..*] of z_i_ewm_screen2_f4_ordim_cnft;

}
