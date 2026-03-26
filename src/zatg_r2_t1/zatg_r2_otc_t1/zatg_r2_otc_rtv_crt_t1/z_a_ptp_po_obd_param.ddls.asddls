@EndUserText.label: 'Abstract view for PTP-OB-I0015'
define abstract entity Z_A_PTP_PO_OBD_PARAM
{
  @Event.context.attribute: 'xsapplant'
  Plant             : werks_d;
//  @Event.context.attribute: 'xsapheaderplant'
//  SupplyingPlant    : werks_d;
  InterfaceType     : abap.char( 8 );
  Name          : abap.char(40);
  City          : abap.char(20);
  @Event.context.attribute: 'xsappotype'
  PurchaseOrderType : bsart;
}
