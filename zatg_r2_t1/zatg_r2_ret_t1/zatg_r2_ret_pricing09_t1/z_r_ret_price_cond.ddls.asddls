@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Price Condition Root View'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_RET_PRICE_COND
  as select from I_SlsPrcgConditionRecord
{
  key ConditionRecord,
      ConditionTable,
      ConditionType,
      ConditionValidityEndDate,
      ConditionValidityStartDate,
      ConditionRateAmount,
      ConditionCurrency,
      ConditionQuantityUnit,
      _SlsPrcgCndnRecdValidity
}
