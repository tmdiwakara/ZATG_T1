/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_PTP_MATERIAL_POS ----------------------------------------*
*CDS Description : Material POS Data - POS Updates ----------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251031     | DS4K905788        --*
*Description : Filter view for POS material updates ---------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.viewEnhancementCategory: [#NONE]
@ObjectModel.usageType:{
  serviceQuality: #B,
  sizeCategory: #L,
  dataClass: #MASTER
}
@EndUserText.label: 'Material POS Data - POS Updates'
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity Z_C_PTP_MATERIAL_POS
  as select from Z_I_ProductSalesDeliveryPOS as POS
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
  key POS.Product                       as Material,
  
  key POS.ProductSalesOrg            as SalesOrganization,
  
  key POS.ProductDistributionChnl           as DistributionChannel,
  
  key POS.Plant                         as Plant,
  
      POS.StoreSaleEndDate as SalesEndDate,
      
      POS.IsPointOfSalesDiscountAllowed as IsPOSDiscountAllowed
      
      // POS-specific fields
      
      // Plant can come from delivery data
      
}
