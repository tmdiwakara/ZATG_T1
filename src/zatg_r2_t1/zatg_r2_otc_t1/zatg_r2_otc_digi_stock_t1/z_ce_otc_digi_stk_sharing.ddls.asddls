@EndUserText.label: 'Digital stock sharing custom entity'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_OTC_DIGISTK_SHARING'
define custom entity Z_CE_OTC_DIGI_STK_SHARING
{
  key website             : abap.char(20);
  key digital_sharing_loc : werks_d;
      physical_stock_loc  : werks_d;
      region_uae          : abap.char(1);
      region_sar          : abap.char(1);
      region_kwt          : abap.char(1);
      brand_co            : abap.char(1);
      brand_ba            : abap.char(1);

}
