@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Physical Inventory Count - Consumption View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_RTL_PHY_INV_COUNT
  provider contract transactional_query
  as projection on Z_R_RTL_PHY_INV_COUNT
{
  key PhysicalInventoryDocument,
  key FiscalYear
}
