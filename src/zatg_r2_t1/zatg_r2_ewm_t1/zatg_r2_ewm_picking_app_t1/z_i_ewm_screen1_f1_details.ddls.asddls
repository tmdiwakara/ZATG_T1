@EndUserText.label: 'Picking App Screen1 F1 Details'
define root abstract entity Z_I_EWM_SCREEN1_F1_DETAILS
{
    key WarehouseNumber : abap.char(4);
    key WarehouseOrder  : abap.numc(10);
    PackMaterial : matnr;
//    PackGuid     : abap.raw(16);
    HandlingUnit : abap.char(20);
    
    _TransferOrderData : composition[0..1] of Z_I_EWM_SCREEN1_F1_TOS;
    _WarehouseDetails  : composition[0..1] of Z_I_EWM_SCREEN1_F1_WO_Details;
}
