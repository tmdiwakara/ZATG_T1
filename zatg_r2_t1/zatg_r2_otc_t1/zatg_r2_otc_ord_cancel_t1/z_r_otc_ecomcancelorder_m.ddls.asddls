@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Manual Cancel'
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_OTC_ECOMCANCELORDER_M
  as select from Z_R_OTC_ECOMCANCELORDER
{
  key SalesOrder,
  key SalesOrderLineItem,
  key OutboundDeliveryNumber,
      DeliveryDocument,
      CustomerReference,
      OrderJourneyStatus,
      OrderJourneyStatusText,
      SourceLocation,
      Material,
      ProductDescription,
      @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      OrderQuantity,
      OrderQuantityUnit,
      OrderDate,
      SalesOrganization,
      DistributionChannel,
      SoldToParty,
      OrderType,
      SalesOrderType,
      OverallProcessingStatus,
      DeliveryProcessingStatus,
      ActualGoodsMovementDate,
      PODStatus,
      ForwardCarrierPartner,
      CancelStatus,
      CancelSource,
      CancelSourceName,
      CancelReference,
      IsPrepayment,
      IslmdPicked,
      Plant,
      PlantName,
      FullfilmentId,
      isEWMDistributed,

      SavedCancelReference,
      ExternalCancelId,
      Waerk,
      ErrorDescription,
      CancelDate,
      CancelReasonCode,
      CreatedBy,
      CreatedByUserName,
      CreatedDate,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt,

      _LogInfo
}
where
  CancelSource = 'M'
