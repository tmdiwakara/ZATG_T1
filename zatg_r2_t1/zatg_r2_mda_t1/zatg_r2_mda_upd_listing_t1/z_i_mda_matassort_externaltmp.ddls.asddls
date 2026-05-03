@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'External Template Download'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDA_MATASSORT_EXTERNALTMP as select distinct from Z_R_MDA_MATERIAL_ASSORTMENT
{
    key Material as Material,
    key Assortment as Assortment,
    key TypeOfListing as Type_of_Listing,
    key ExtConceVendorNme as Vendor_Name, //External_Concession_Vendor_Nam,    
    key BrandName as Brand_Name
}
