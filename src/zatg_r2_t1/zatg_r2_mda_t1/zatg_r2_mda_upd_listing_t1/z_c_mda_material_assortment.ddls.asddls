@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Material Assortment'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_MDA_MATERIAL_ASSORTMENT
  provider contract transactional_query
  as projection on Z_R_MDA_MATERIAL_ASSORTMENT
{
  key FileType,
  key Material,
  key Assortment,
  key TypeOfListing,
      Vendor,
      ExtConceVendorNme,
      BrandName,
      AssortmentModule,
      ModuleDescription,
      InventoryCheckBox,
      ListingProcedures,
      ValidFrom,
      ValidTo,
      ProcessingStatus,
      ProcessingTime,
      ProcessingDate,
      UserId
}
