@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Physical Inventory Count - Root view'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_R_RTL_PHY_INV_COUNT
  as select from I_PhysInvtryDocHeader
{
  key PhysicalInventoryDocument,
  key FiscalYear
}
