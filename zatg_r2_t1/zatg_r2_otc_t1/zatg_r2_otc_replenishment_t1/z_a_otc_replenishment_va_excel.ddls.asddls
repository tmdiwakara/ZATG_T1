@EndUserText.label: 'Abstract view for replenishment varient excel read'
define abstract entity Z_A_OTC_REPLENISHMENT_VA_EXCEL
{
  @EndUserText.label    : 'Product'
  Product        : abap.char(18);

  @EndUserText.label    : 'Suppling DC'
  SupplyingDC    : abap.char(4);

  @EndUserText.label    : 'Supplier'
  Supplier       : lifnr;

  @EndUserText.label    : 'Purchasing Organization'
  PurchasingOrg  : ekorg;

  @EndUserText.label    : 'From Date'
  FromDateVal    : datum;

  @EndUserText.label    : 'To Date'
  ToDateVal      : datum;

  @EndUserText.label    : 'Fixed Indicator'
  FixedIndicator : abap.char(1);
}
