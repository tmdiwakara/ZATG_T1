@EndUserText.label: 'Promotions & Markdown Ite Index'
@AbapCatalog.dataMaintenance: #RESTRICTED
@AccessControl.authorizationCheck: #NOT_REQUIRED
define table function Z_I_RET_MARKDOWNEVNTITM_INDEX
returns
{
  Client    : mandt;
  EventID   : zeventid;
  PricePlan : zwrf_ppw_ppdnr;
  RowIndex  : zchar3;

}
implemented by method
  zcl_ret_promo_markdown_summary=>GETITEMINDEX;
