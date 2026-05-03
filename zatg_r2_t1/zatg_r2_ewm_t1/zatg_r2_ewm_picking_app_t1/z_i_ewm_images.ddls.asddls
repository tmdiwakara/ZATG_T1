@EndUserText.label: 'Picking App Images'
define root abstract entity Z_I_EWM_IMAGES
{
  key WarehouseOrder            : abap.numc(10);
  key Product     : matnr;

      _ProductURL : composition [0..*] of Z_I_EWM_IMAGES_URL;
}
