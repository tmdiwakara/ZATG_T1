@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Product Cost Excel'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_R_MDA_PRODCOST_EXCEL
  as select from Z_R_MDA_PRODCOST
{
      @EndUserText.label: 'Country'
  key Country,
      @EndUserText.label: 'Cost Detail'
  key CostDetail,
      @EndUserText.label: 'Category'
  key Category,
      @EndUserText.label: 'Notifying Body'
  key NotifyingBody,
      @EndUserText.label: 'Cost Driver'
  key CostDriver,
      @EndUserText.label: 'Cost in AED'
      CostInAed
}
