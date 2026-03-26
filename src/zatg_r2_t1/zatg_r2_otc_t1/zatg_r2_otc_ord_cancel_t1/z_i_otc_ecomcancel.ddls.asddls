@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #L,
    dataClass: #TRANSACTIONAL
}
@EndUserText.label: 'E-Commerce Order Cancel Information'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_OTC_ECOMCANCEL
  as select from zotc_ecomcanc
{
  key sales_order           as SalesOrder,
  key line_item             as SalesOrderLineItem,
  key case when outbound_delivery is initial or outbound_delivery is null then '0000000000'
  else outbound_delivery
  end                       as OutboundDeliveryNumber,
  key external_cancel_id    as ExternalCancelId,
      cancel_reference      as CancelReference,
      customer_reference    as CustomerReference,
      order_type            as OrderType,
      order_journey_status  as OrderJourneyStatus,
      source_location       as SourceLocation,
      product_description   as ProductDescription,
      @Semantics.amount.currencyCode: 'OrderQuantityUnit'
      order_qty             as OrderQuantity,
      order_qty_unit        as OrderQuantityUnit,
      waerk                 as Waerk,
      cancel_status         as CancelStatus,
      error_description     as ErrorDescription,
      cancel_source         as CancelSource,
      cancel_source_name    as CancelSourceName,
      retry_count           as RetryCount,
      cancel_date           as CancelDate,
      cancel_reason_code    as CancelReasonCode,
      is_partial_cancel     as IsPartialCancel,
      is_ewm_done           as IsEWMDone,
      created_by            as CreatedBy,
      created_date          as CreatedDate,
      last_changed_by       as LastChangedBy,
      last_changed_at       as LastChangedAt,
      local_last_changed_at as LocalLastChangedAt
}
