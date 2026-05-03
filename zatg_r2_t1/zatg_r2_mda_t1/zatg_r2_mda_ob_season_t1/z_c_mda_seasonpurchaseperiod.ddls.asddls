@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption Z_R_MDA_SEASONPURCHASEPERIOD'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_C_MDA_SEASONPURCHASEPERIOD
  provider contract transactional_query
  as projection on Z_R_MDA_SEASONPURCHASEPERIOD
{
  key ConditionRecord,
  key ProductSeasonYear,
  key ProductSeason,
  key ProductCollection,
  key ProductTheme,
      PurchasingOrganization
      //    ,
      //    PurchasingGroup,
      //    Supplier,
      //    DeliveryStartDate,
      //    DeliveryEndDate,
      //    OrderStartDate,
      //    OrderEndDate,
      //    CreatedByUser,
      //    CreationDate,
      //    CreationTime,
      //    LastChangedByUser,
      //    LastChangeDate,
      //    LastChangeTime,
      //    /* Associations */
      //    _ChangedByUser,
      //    _CreatedByUser,
      //    _PurchasingGroup,
      //    _PurchasingOrganization,
      //    _Season,
      //    _Supplier
}
