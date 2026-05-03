@EndUserText.label: 'Price Condition Abstract View for Payload'
define abstract entity Z_A_RET_PRICE_COND_PAYLOAD
{
  @Event.qualifiesEventType: true
  @Event.context.attribute : 'xsapconditiontype'
  ConditionType            : kschl;
  AffectedConditionRecords : char255;
}
