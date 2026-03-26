@EndUserText.label: 'Abstract entity for Mat Inspection data'
define abstract entity Z_A_OTC_INSPECTION_DET
{
  key delivery_no     : abap.char(10);
  key delivery_item   : abap.numc(6);
      insp_no         : abap.char(12);
      insp_code       : abap.char(50);
      fu_code         : abap.char(70);
      refund_control  : abap.char(1);
      refund_code     : abap.char(3);
      cmr_quantity    : abap.dec(15,3);
      refund_released : abap_boolean;
      vendor          : abap.char(10);
      nxt_plant       : abap.char(4);
      qty_inspected   : abap.dec(13,3);
      lgort : abap.char(4);

}
