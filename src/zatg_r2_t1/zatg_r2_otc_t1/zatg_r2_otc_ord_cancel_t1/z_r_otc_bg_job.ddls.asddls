@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Root CDS View for BG Job'
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_BG_JOB
  as select from zotc_ecomcanc as EcomCancellation
{
  key outbound_delivery  as OutboundDelivery,
  key sales_order        as SalesOrder,
  key line_item          as SalesOrderLineItem,
  key external_cancel_id as ExternalCancelId,
      cancel_source      as CancelSource
}
