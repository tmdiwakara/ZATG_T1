@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Ready-To-Order Screen'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_PTP_PinnacleReadyToOrder
  as select distinct from Z_I_PTP_MaterialVariantsTree
{
  key NodeId,
  key ParentNodeId,
  key HierarchyLevel,
  key GenericMaterial,
  key VariantMaterial,
  key Brand,
  key Plant,
  key Season,
  key SupplierPlant,
      DrillState,
      StorageLocation,
      ColorSize,
      MaterialHierarchyCategory,
      MaterialDescription,
      cast(concat(VariantMaterial ,  Colour) as abap.char(255)) as ProductImgName,
      Gender,
      Colour,
      Class,
      COO,
      PurchasingGroup
}
