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
define view entity Z_C_PTP_READYTOORDERMATERIALS
  as select distinct from Z_I_PTP_MATERIALVARIANTLIST
   
{

  key Z_I_PTP_MATERIALVARIANTLIST.GenericMaterial,
  key Z_I_PTP_MATERIALVARIANTLIST.VariantMaterial,
  key Z_I_PTP_MATERIALVARIANTLIST.Brand,
  key Z_I_PTP_MATERIALVARIANTLIST.Season,
  key Z_I_PTP_MATERIALVARIANTLIST.SupplierPlant,
  key Z_I_PTP_MATERIALVARIANTLIST.ReceivingPlant,
      Z_I_PTP_MATERIALVARIANTLIST.StorageLocation,
      Z_I_PTP_MATERIALVARIANTLIST.ColorSize,
      Z_I_PTP_MATERIALVARIANTLIST.MaterialHierarchyCategory,
      Z_I_PTP_MATERIALVARIANTLIST.MaterialDescription,
      Z_I_PTP_MATERIALVARIANTLIST.Gender,
      cast(concat(Z_I_PTP_MATERIALVARIANTLIST.VariantMaterial ,  Z_I_PTP_MATERIALVARIANTLIST.Colour) as abap.char(255)) as ProductImgName,
      @Semantics.quantity.unitOfMeasure : 'BaseUnit'
      Z_I_PTP_MATERIALVARIANTLIST.AvailableStock,
      Z_I_PTP_MATERIALVARIANTLIST.BaseUnit,
      Z_I_PTP_MATERIALVARIANTLIST.Colour,
      Z_I_PTP_MATERIALVARIANTLIST.Class,
      Z_I_PTP_MATERIALVARIANTLIST.COO,
      Z_I_PTP_MATERIALVARIANTLIST.PurchasingGroup,
      Z_I_PTP_MATERIALVARIANTLIST.CompanyCode,
      Z_I_PTP_MATERIALVARIANTLIST.SupplierCompanyCode,
      Z_I_PTP_MATERIALVARIANTLIST.PurchasingOrganization,
      //    ++ Add FSD amendment here TM6753++ 
      Z_I_PTP_MATERIALVARIANTLIST.ConsignmentVendor
      //    ++ End of FSD amendment TM6753++ 
}
//where PurchaseOrderItem.Material is null

//where Z_I_PTP_MATERIALVARIANTLIST.VariantMaterial <> '000000200000088001'
