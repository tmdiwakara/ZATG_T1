@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for Material Assortment'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_I_MDA_MATERIAL_ASSORTMENT
  as select from ztmda_assort_mat

{
  key file_type            as FileType,
  key material             as Material,
  key assortment           as Assortment,
  key type_of_listing      as TypeOfListing,
      vendor               as Vendor,
      ext_conce_vendor_nme as ExtConceVendorNme,
      brand_name           as BrandName,
      assortment_module    as AssortmentModule,
      module_description   as ModuleDescription,
      inventory_check_box  as InventoryCheckBox,
      listing_procedures   as ListingProcedures,
      valid_from           as ValidFrom,
      valid_to             as ValidTo,
      processing_status    as ProcessingStatus,
      processing_time      as ProcessingTime,
      processing_date      as ProcessingDate,
      user_id              as UserId
}
