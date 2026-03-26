@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for Z_R_OTC_ECOMCANCELLATION'
@ObjectModel.semanticKey: [ 'CustomerReference', 'SalesOrder', 'SalesOrderLineItem' ]
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_ECOMCANCELLATION
  provider contract transactional_query
  as projection on Z_R_OTC_ECOMCANCELLATION
{
  key       SalesOrder,
  key       SalesOrderLineItem,
  key       OutboundDelivery,
  key       ExternalCancelID,
            CustomerReference,
            OrderType,
            CancelReference,
            OrderJourneyStatus,
            _StatusText.PropertyVal1 as OrderJourneyStatusText,
            SourceLocation,
            ProductDescription,
            OrderQty,
            OrderQtyUnit,
            Waerk,
            CancelStatus,
            ErrorDescription,
            CancelSource,
            CancelSourceName,
            CancelDate,
            CancelReasonCode,
            IsPartialCancel,
            CreatedDate,
            LastChangedAt

}
