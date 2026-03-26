/*
*-----------------------------------------------------------------------
* Spec ID     : MDA-OB-I0006
* Author      : Basavaraj MM - Rizing
* Func owner  : Murugan Mallaiyasamy - Rizing
* Date        : 12-06-2025
* TR Number   : DS4K901650
* Description : Final Consumption CDS View
*-----------------------------------------------------------------------
*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Final Consumption CDS View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_MDA_FINALMODEL
  provider contract transactional_query
  as projection on Z_R_MDA_finalmodel
{

      @Consumption.filter.selectionType: #SINGLE
  key Product,
      @Consumption.filter.selectionType: #SINGLE
      ConditionRecord,
      @Consumption.filter.selectionType: #SINGLE
      PurchaseInfoRecord,
      //    conditionrec,
      Brand,
      Phase,
      PhaseDescription,
      Season,
      SeasonDescription,
      Theme,
      ThemDescription,
      EAN, --ProductStandardID,
      S4HANAItemParent,
      //    RmsItemParent,
      ProductDescription,
      // rms_item as Product CPI side can map the Product
      // Product phase which is already avaiable
      //Seacon is already avaiable
      VendorProductNumber,

      ColorCode,
      SizeCode,

      Industry,
      IndustryDescription,
      Division,
      DivisionDescription,
      GroupCode,
      GroupDescription,
      BuyingGroup,
      BuyingGroupDescription,
      Department,
      DepartmentDescription,
      ProductGroup,
      ProductGroupDescription,
      ProductSubgroupDescription,
      ProductSubgroup,
      Gender,
      GenderDescription,
      MerchandiseCategory,
      //  EndDate,
      //   Plant,
      //    conditionrec, //
      //    conditiontype, //

      //existing projections
      //    ConditionRecord,
      ConditionType,
      ConditionValidFrom,
      ConditionValidTo,
      vkrog,
      vtweg,
      /* Associations */

      ProductDescAttributes,
      ProductDescHts,
      ProductDescLocations,
      ProductDescSuppSites
}
