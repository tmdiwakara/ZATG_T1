@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'E-Commerce Order Cancel Information'
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_OTC_ECOMCANCELORDER
  as select distinct from Z_I_OTC_EcomCancelOrderData as main
    left outer join       Z_I_OTC_ECOMCANCEL          as _EComCancel on  _EComCancel.SalesOrder         = main.SalesOrder
                                                                     and _EComCancel.SalesOrderLineItem = main.SalesOrderLineItem
    left outer join       Z_I_USERVH                  as _CreatedBy  on _EComCancel.CreatedBy = _CreatedBy.UserID
  association [0..*] to Z_I_OTC_ECOMCANCELLOG as _LogInfo on  $projection.SavedCancelReference = _LogInfo.CancelReference
                                                          and _LogInfo.CancelReference         is not initial
{
  key  main.SalesOrder,
  key  main.SalesOrderLineItem,
  key  main.OutboundDeliveryNumber,
       main.DeliveryDocument,
       main.CustomerReference,
       main.OrderJourneyStatus,
       main._StatusText[1: PropSeq=concat('00', $projection.orderjourneystatus)].PropertyVal1 as OrderJourneyStatusText,
       main.SourceLocation,
       main.Material,
       main.ProductDescription,
       @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
       main.OrderQuantity,
       main.OrderQuantityUnit,
       main.OrderDate,
       main.SalesOrganization,
       main.DistributionChannel,
       main.SoldToParty,
       main.OrderType,
       main.OverallProcessingStatus,
       main.DeliveryProcessingStatus,
       main.ActualGoodsMovementDate,
       main.PODStatus,
       main.ForwardCarrierPartner,
       main.CancelReference,
       main.FiDocnumber,
       main.IsPrepayment,
       main.IslmdPicked,
       main.Plant,
       main.PlantName,
       main.FullfilmentId,
       main.isEWMDistributed,

       case main.OrderType
           when 'ZE21' then 'R'
           else 'F'
           end                                                                                as SalesOrderType,
       case
       when ( _EComCancel.CancelStatus is null or _EComCancel.CancelStatus is initial ) then 'Not Yet Started'
       else _EComCancel.CancelStatus
       end                                                                                    as CancelStatus,
       _EComCancel.CancelSource,
       _EComCancel.CancelSourceName,
       _EComCancel.ExternalCancelId,
       _EComCancel.Waerk,
       _EComCancel.ErrorDescription,
       _EComCancel.RetryCount,
       _EComCancel.CancelDate,
       _EComCancel.CancelReasonCode,
       _EComCancel.IsPartialCancel,
       _EComCancel.CreatedBy,
       _CreatedBy.PersonFullName                                                              as CreatedByUserName,
       _EComCancel.CreatedDate,
       _EComCancel.LastChangedBy,
       _EComCancel.LastChangedAt,
       _EComCancel.LocalLastChangedAt,
       _EComCancel.CancelReference                                                            as SavedCancelReference,
       //Associations
       _LogInfo
}
