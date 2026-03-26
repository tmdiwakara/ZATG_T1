@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Ounass PO Header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_OUNASSPO_header
  provider contract transactional_query
  as projection on z_r_otc_ounasspurord
{

  key Reqno,
      PoNum,
      FromLoc,
      ToLoc,
      InvType,
      ExpDcDate,
      Comments,
      TsfType,
      ReqStatus,
      TsfStatus,
      ErrorMsg,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,

      _Item : redirected to composition child Z_C_OTC_OUNASS_itm

}
