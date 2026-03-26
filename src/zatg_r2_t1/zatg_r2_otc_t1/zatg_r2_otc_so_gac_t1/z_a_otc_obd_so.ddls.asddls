@EndUserText.label: 'Abstract view for OBD and SO'
define abstract entity Z_A_OTC_OBD_SO
{
  SalesOrder     : vbeln_va;
  @Event.context.attribute: 'xsaptype'
  SalesOrderType : auart;
//  Plant          : werks_d;

}
