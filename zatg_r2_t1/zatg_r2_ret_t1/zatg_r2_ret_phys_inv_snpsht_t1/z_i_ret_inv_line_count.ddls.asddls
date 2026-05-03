@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Item counts'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RET_INV_LINE_COUNT as select from I_PhysInvtryDocItem
{
  PhysicalInventoryDocument,
  FiscalYear,
  count(*) as LineItemCount
}
group by
  PhysicalInventoryDocument,
  FiscalYear
