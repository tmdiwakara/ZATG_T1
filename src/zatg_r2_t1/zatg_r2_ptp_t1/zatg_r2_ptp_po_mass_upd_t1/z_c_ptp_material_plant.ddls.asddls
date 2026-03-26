/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_PTP_MATERIAL_MASTER -------------------------------------*
*CDS Description : Material Master Data - Global/SiteWise/Char Updates --*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251031     | DS4K905788        --*
*Description : Filter view for Global/SiteWise/Char material updates ----*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Master Plant Data'
@ObjectModel.usageType:{
  serviceQuality: #B,
  sizeCategory: #L,
  dataClass: #MASTER
}
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity Z_C_PTP_MATERIAL_PLANT
  as select from I_Product as Product
    left outer join I_ProductPlantBasic as Plant on Product.Product = Plant.Product
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
  key Product.Product                   as Material,
      
      @Search.defaultSearchElement: true
      Product.ProductType               as MaterialType,
      
      @Search.defaultSearchElement: true
      Product.ProductGroup              as MaterialGroup,
      
      // Global Material Update fields
      Product.CrossPlantStatus          as MaterialStatus,
      Product.CreationDate              as CreatedOn,
      Product.LastChangeDate            as ChangedOn,
      
      // SiteWise Material Update fields
      Plant.Plant                       as Plant,
      Plant.MRPResponsible              as MRPController,
      Plant.CountryOfOrigin             as CountryOfOrigin,
      
      // Characteristics Update fields (Brand used for both Global and Char)
      cast('' as abap.char(40))         as Brand,
      
      // Additional useful fields
      Product.ProductOldID              as OldMaterialNumber,
      Product.BaseUnit                  as BaseUnitOfMeasure
}
