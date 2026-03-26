@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Order Cancel Data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #L,
    dataClass: #TRANSACTIONAL
}
define root view entity Z_C_OTC_ECOMCANCEL
  provider contract transactional_query
  as projection on Z_R_OTC_ECOMCANCEL
{
  key SalesOrder,
  key SalesOrderLineItem,
  key OutboundDeliveryNumber,
  key ExternalCancelId,
      CancelReference,
      CustomerReference,
      OrderType,
      OrderJourneyStatus,
      SourceLocation,
      ProductDescription,
      @Semantics.amount.currencyCode: 'OrderQuantityUnit'
      OrderQuantity,
      OrderQuantityUnit,
      Waerk,
      CancelStatus,
      ErrorDescription,
      CancelSource,
      CancelSourceName,
      RetryCount,
      CancelDate,
      CancelReasonCode,
      IsPartialCancel
}
