@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for Inventory Snapshot'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_RET_PHYSINVTORY
  as select from I_PhysInvtryDocHeader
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
