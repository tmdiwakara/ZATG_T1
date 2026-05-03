@EndUserText.label: 'Confirm Work Order Task'
define root abstract entity Z_I_EWM_SCREEN2_F12_SERAIL

{
  key WarehouseNumber           : abap.char(4);
  key WarehouseOrder            : abap.numc(10);

      _RFSn           : composition[1] of z_i_ewm_screen2_f12_rf_sn;
      _RfSernr        : composition [1..*] of Z_I_EWM_SCREEN2_F12_SERNR;

}
