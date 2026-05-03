@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for Determine Billing Order Channel'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity z_i_mdm_BILLORDCHL as select from zrtl_billordchl
{
    key stock_owner as StockOwner,
    key order_channel_id as OrderChannelId,
    order_channel_bill as OrderChannelBill
}
