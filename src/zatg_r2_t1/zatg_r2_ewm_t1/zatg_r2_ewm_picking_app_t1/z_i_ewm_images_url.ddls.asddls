@EndUserText.label: 'Picking APP Image URL'
define abstract entity Z_I_EWM_IMAGES_URL
{
  key WarehouseOrder : abap.numc(10);
  key Product        : matnr;

      ProductURL     : abap.string(0);
      _Products      : association to parent Z_I_EWM_IMAGES on  $projection.Product        = _Products.Product
                                                            and $projection.WarehouseOrder = _Products.WarehouseOrder;
}
