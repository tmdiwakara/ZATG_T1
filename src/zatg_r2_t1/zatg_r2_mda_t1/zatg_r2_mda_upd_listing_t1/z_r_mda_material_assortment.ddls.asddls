@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for Material Assortment'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_MDA_MATERIAL_ASSORTMENT
  as select from Z_I_MDA_MATERIAL_ASSORTMENT
{
  key FileType,
  key Material,
  key Assortment,
  key TypeOfListing,
      
      ExtConceVendorNme,
      BrandName,
      Vendor,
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
