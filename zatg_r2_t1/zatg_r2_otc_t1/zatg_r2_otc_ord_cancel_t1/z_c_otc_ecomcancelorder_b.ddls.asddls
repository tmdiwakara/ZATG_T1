/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_OTC_ECOMCANCELORDER_B                   -----------------*
*CDS Description : Boundary Cancellations                    ------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  202501022     | DS4K903129      --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Boundary Cancellations'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_ECOMCANCELORDER_B
  provider contract transactional_query
  as projection on Z_R_OTC_ECOMCANCELORDER_B
{
  key SalesOrder,
  key SalesOrderLineItem,
  key OutboundDeliveryNumber,
  key ExternalCancelId,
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
      FullfilmentId,
      isEWMDistributed,

      @ObjectModel.text.element: [ 'PlantName' ]
      Plant,
      PlantName,

      CancelDate,
      IsPartialCancel,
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
