@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'E-Commerce Order Cancel Information'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_ECOMCANCELORDER
  provider contract transactional_query
  as projection on Z_R_OTC_ECOMCANCELORDER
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
      CancelReference,
      SavedCancelReference,
      IsPrepayment,
      IslmdPicked,
      @ObjectModel.text.element: [ 'PlantName' ]
      Plant,
      PlantName,
      FullfilmentId,

      ExternalCancelId,
      Waerk,
      CancelDate,
      CancelReasonCode,
      IsPartialCancel,
      CancelStatus,
      CancelSource,
      CancelSourceName,

      _LogInfo
}
where
     CancelStatus = 'Not Yet Started'
  or CancelSource = 'M'
