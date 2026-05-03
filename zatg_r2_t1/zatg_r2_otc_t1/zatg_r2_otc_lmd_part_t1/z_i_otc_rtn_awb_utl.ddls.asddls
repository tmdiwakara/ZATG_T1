@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for ZOTC_RTN_AWB_UTL table'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #L,
    dataClass: #TRANSACTIONAL
}
define view entity Z_I_OTC_RTN_AWB_UTL
  as select from zotc_rtn_awb_utl
{
  key sl_no       as SlNo,
      delivery    as Delivery,
      return_awb  as ReturnAwb,
      rev_shipper as rev_shipper,
      rev_shipping_label as rev_shipping_label,
      rev_tracking_url as rev_tracking_url,
      utilize     as Utilize
}
