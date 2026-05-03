@EndUserText.label: 'Abstract Entity for Picking Create HU'
define abstract entity Z_I_EWM_CREATE_HU
{
  ProductUUID : /scwm/de_who_id;
  Product     : matnr;
  PackMaterial: matnr;
  PickHu      : abap.char(20);
}
