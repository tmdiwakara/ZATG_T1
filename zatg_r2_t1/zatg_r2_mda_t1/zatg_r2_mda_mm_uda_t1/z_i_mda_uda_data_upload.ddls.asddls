@EndUserText.label: 'UDA Material Master Upload'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_MDA_UDA_DATA_UPLD'
define root custom entity Z_I_MDA_UDA_DATA_UPLOAD
{
  key Uuid           : abap.char(32);
      Content        : abap.rawstring(0);
      UdaCreate      : abap.char(1);
      UdaAssign      : abap.char(1);
      classification : abap.char(10);
      UdaId          : abap.numc(6);
      UdaIdHigh      : abap.numc(6);
      Material       : matnr;
      MaterialHigh   : matnr;
      UploadUda      : abap.char(1);
      DownloadUda    : abap.char(1);
      DeleteUda      : abap.char(1);
}
