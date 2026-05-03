@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Price Condition Consumption View'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_C_RET_PRICE_COND
  provider contract transactional_query
  as projection on Z_R_RET_PRICE_COND

{
  key ConditionRecord,
      ConditionTable,
      ConditionType,
      ConditionValidityEndDate,
      ConditionValidityStartDate,
      ConditionRateAmount,
      ConditionCurrency,
      ConditionQuantityUnit,
      /* Associations */
      _SlsPrcgCndnRecdValidity

}
