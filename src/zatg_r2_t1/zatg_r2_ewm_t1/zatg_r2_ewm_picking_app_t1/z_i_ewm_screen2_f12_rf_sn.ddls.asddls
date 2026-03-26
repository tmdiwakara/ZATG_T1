@EndUserText.label: 'RF Serial Number Creation'
define abstract entity Z_I_EWM_SCREEN2_F12_RF_SN

{
  key WarehouseNumber      : abap.char(4);
  key WarehouseOrder       : abap.numc(10);

      tanum   : abap.numc(12);
  matnr           : matnr;
  matid           : abap.raw(16);
  huident         : abap.char(20);
  @Semantics.quantity.unitOfMeasure : 'altme'
  nista           : abap.quan(31,2);
  altme           : abap.unit(3);
  nosn            : abap.numc(5);
  colsn           : abap.numc(5);
  doccat          : /scwm/de_doccat;
  docid           : /scwm/de_docid;
  itmid           : /scwm/de_itmid;
  serid           : abap.char(30);
  sn_type         : /scwm/de_ser_stock;
  vlenr           : abap.char(20);
  vlpla           : abap.char(18);
  sguid_hu        : /scwm/guid_hu;
  guid_stock0     : abap.raw(16);
  qdoccat         : /scwm/de_doccat;
  qdocid          : /scwm/de_docid;
  qitmid          : /scwm/de_itmid;
  inspid          : /scwm/de_inspid;
  idplate         : /scwm/de_idplate;
  difty           : abap.char(1);
  last_step       : abap.char(6);
  diff_screen     : abap.char(1);
  return_fcode    : abap.char(6);
  sn_call         : abap_boolean;
  flg_autosn_off  : abap_boolean;
  inv_no_checks   : abap_boolean;
  inv_mat_line    : abap.char(3);
  selno           : abap.char(5);
  selsn           : abap.char(5);
  lsck_screen     : abap.char(1);
  uii             : abap.char(72);
  flg_read_only   : abap.char(1);
  entitled        : /scwm/de_entitled;
  serid_barc      : abap.char(255);
  predef_sn_verif : abap.char(1);

      _Screen2F12Screen    : association to parent  Z_I_EWM_SCREEN2_F12_SERAIL
                              on  $projection.WarehouseNumber = _Screen2F12Screen.WarehouseNumber
                             and $projection.WarehouseOrder   = _Screen2F12Screen.WarehouseOrder;
}
