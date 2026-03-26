@EndUserText.label: 'Picking App Screen2 F4 WT List'
define root abstract entity Z_I_EWM_SCREEN2_F4_BIDF

{
  key WarehouseNumber : abap.char(4);
  key WarehouseOrder  : abap.numc(10);
      status          : abap.char(10);
      _WoTask         : composition [0..1] of Z_I_EWM_CONFIRM_WO_TASK;
      _WoOrdimtt      : composition [0..*] of Z_I_EWM_SCREEN2_BIDF_ORDIM_CNF;

}
