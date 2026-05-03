@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Order Cancel Data'
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #L,
    dataClass: #TRANSACTIONAL
}
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_OTC_ECOMCANCEL
  as select from Z_I_OTC_ECOMCANCEL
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
      IsPartialCancel,
      @Semantics.user.createdBy: true
      CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      CreatedDate,
      @Semantics.user.lastChangedBy: true
      LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      LastChangedAt,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      LocalLastChangedAt
}
