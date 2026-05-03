/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_R_OTC_ECOMCANCELORDER_B                   -----------------*
*CDS Description : Boundary Cancellations                    ------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  202501022     | DS4K903129      --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Boundary Cancellations'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_ECOMCANCELORDER_B
  as select from Z_R_OTC_ECOMCANCELORDER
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
      Waerk,
      ErrorDescription,
      RetryCount,
      CancelDate,
      CancelReasonCode,
      IsPartialCancel,
      CreatedBy,
      CreatedByUserName,
      CreatedDate,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt,

      _LogInfo
}
where
      CancelSource     = 'B'
