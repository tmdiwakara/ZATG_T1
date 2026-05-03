@EndUserText.label: 'Material Doc Filter'
define abstract entity Z_A_PTP_MaterialDoc_Filter
{
  @Event.context.attribute: 'xsapplant'
  Plant             : werks_d;

  @Event.context.attribute: 'xsapgmvt'
  GoodsMovementType : zdebwart;

  @Event.context.attribute: 'xsapsplstock'
  SpecialStockType  : sobkz;
}
