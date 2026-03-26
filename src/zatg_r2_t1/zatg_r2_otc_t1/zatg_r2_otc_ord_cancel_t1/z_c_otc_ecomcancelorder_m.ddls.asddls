@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Manual Cancel'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_ECOMCANCELORDER_M
  provider contract transactional_query
  as projection on Z_R_OTC_ECOMCANCELORDER_M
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
      IsPrepayment,
      IslmdPicked,
      FullfilmentId,
      @ObjectModel.text.element: [ 'PlantName' ]
      Plant,
      PlantName,
      isEWMDistributed,

      SavedCancelReference,
      CancelStatus,
      CancelSource,
      CancelSourceName,
      @ObjectModel.text.element: [ 'CreatedByUserName' ]
      @UI.textArrangement: #TEXT_LAST
      CreatedBy,
      @Semantics.text: true
      @UI.hidden: true
      CreatedByUserName,
      LastChangedAt,

      _LogInfo

}
