@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: '##GENERATED ZOTC_ECOMCANC'
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_ECOMCANCELLATION
  as select from zotc_ecomcanc as EcomCancellation

  association to Z_I_CA_PARAMETER as _StatusText on  _StatusText.RicefID            = 'OTC-E0020'
                                                 and $projection.OrderJourneyStatus = _StatusText.PropSeq
{
  key sales_order           as SalesOrder,
  key line_item             as SalesOrderLineItem,
  key outbound_delivery     as OutboundDelivery,
  key external_cancel_id    as ExternalCancelID,
      customer_reference    as CustomerReference,
      order_type            as OrderType,
      cancel_reference      as CancelReference,
      order_journey_status  as OrderJourneyStatus,
      source_location       as SourceLocation,
      product_description   as ProductDescription,
      @Semantics.amount.currencyCode: 'OrderQtyUnit'
      order_qty             as OrderQty,
      order_qty_unit        as OrderQtyUnit,
      waerk                 as Waerk,
      cancel_status         as CancelStatus,
      error_description     as ErrorDescription,
      cancel_source         as CancelSource,
      cancel_source_name    as CancelSourceName,
      cancel_date           as CancelDate,
      cancel_reason_code    as CancelReasonCode,
      is_partial_cancel     as IsPartialCancel,
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_date          as CreatedDate,
      @Semantics.user.localInstanceLastChangedBy: true
      last_changed_by       as LastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      last_changed_at       as LastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,

      _StatusText

}
