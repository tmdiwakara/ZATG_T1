@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for eCom Cancellations'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define view entity Z_C_OTC_EcomCancelOrderData
  as select distinct from Z_I_OTC_EcomCancelOrderData
{
  key SalesOrder,
  key SalesOrderLineItem,

      OrderType,

      // Customer Reference
      CustomerReference,

      // OBD # (Outbound Delivery Number)
      OutboundDeliveryNumber,

      // Order Journey Status
      @ObjectModel.text.element: [ 'OrderJourneyStatusText' ]
      OrderJourneyStatus,

      // Status text for better UI display
      case OrderJourneyStatus
        when '01' then _StatusText[1:PropSeq = '0001'].PropertyVal1
        when '02' then _StatusText[1:PropSeq = '0002'].PropertyVal1
        when '03' then _StatusText[1:PropSeq = '0003'].PropertyVal1
        when '04' then _StatusText[1:PropSeq = '0004'].PropertyVal1
        when '05' then _StatusText[1:PropSeq = '0005'].PropertyVal1
        when '06' then _StatusText[1:PropSeq = '0006'].PropertyVal1
        when '07' then _StatusText[1:PropSeq = '0007'].PropertyVal1
        when '08' then _StatusText[1:PropSeq = '0008'].PropertyVal1
        else 'Unknown'
      end           as OrderJourneyStatusText,

      // Order Status - derived from overall processing status
      case OverallProcessingStatus
        when 'A' then 'Open'
        when 'B' then 'Partially Processed'
        when 'C' then 'Completely Processed'
        else 'Unknown'
      end           as OrderStatus,

      // Source Location
      SourceLocation,

      // Product Description
      ProductDescription,

      // Order Qty with unit
      @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      OrderQuantity as OrderQty,
      OrderQuantityUnit

}
