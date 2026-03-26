@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for return order cancellation'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_OTC_RETURN_CANCEL
  as select from zotc_ecomcanc
{
  key sales_order           as SalesOrder,
  key line_item             as LineItem,
  key outbound_delivery     as OutboundDelivery,
  key external_cancel_id    as ExternalCancelId,
  key order_type            as OrderType,
      cancel_reference      as CancelReference,
      customer_reference    as CustomerReference,
      order_journey_status  as OrderJourneyStatus,
      source_location       as SourceLocation,
      product_description   as ProductDescription,
      //      order_qty             as OrderQty,
      //      order_qty_unit        as OrderQtyUnit,
      waerk                 as Waerk,
      cancel_status         as CancelStatus,
      error_description     as ErrorDescription,
      cancel_source         as CancelSource,
      cancel_source_name    as CancelSourceName,
      cancel_date           as CancelDate,
      cancel_reason_code    as CancelReasonCode,
      is_partial_cancel     as IsPartialCancel,
      created_by            as CreatedBy,
      created_date          as CreatedDate,
      last_changed_by       as LastChangedBy,
      last_changed_at       as LastChangedAt,
      local_last_changed_at as LocalLastChangedAt
}
