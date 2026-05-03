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
@AbapCatalog.viewEnhancementCategory: [#NONE]
@EndUserText.label: 'Material Master Data - Global/SiteWise/Char Updates'
@ObjectModel.usageType:{
  serviceQuality: #B,
  sizeCategory: #L,
  dataClass: #MASTER
}
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity Z_C_PTP_MATERIAL_MASTER
  as select from I_Product as Product
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
  key Product.Product                                                   as Material,

      Product.CountryOfOrigin                                           as CountryOfOrigin,

      Product._Text[1:Language = $session.system_language ].ProductName as MaterialDescription,

      // Characteristics Update fields (Brand used for both Global and Char)
      Product.Brand                                                     as Brand


}
