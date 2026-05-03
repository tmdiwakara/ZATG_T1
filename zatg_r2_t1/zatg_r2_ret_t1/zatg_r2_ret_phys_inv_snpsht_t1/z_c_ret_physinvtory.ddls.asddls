@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View For Inventory Snapshot'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_RET_PHYSINVTORY
  provider contract transactional_query
  as projection on Z_R_RET_PHYSINVTORY
{
  key PhysicalInventoryDocument,
  key FiscalYear,
      InventoryTransactionType,
      Plant,
      StorageLocation,
      InventorySpecialStockType,
      DocumentDate,
      PhysInventoryPlannedCountDate,
      PhysicalInventoryLastCountDate,
      PostingDate,
      FiscalPeriod,
      CreatedByUserName
}
