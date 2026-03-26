@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Display Sales Prices'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: {
    serviceQuality: #C,
    sizeCategory: #L,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity Z_C_RET_DISPLAYSALESPRICES
  provider contract transactional_query
  as projection on Z_R_RET_DISPLAYSALESPRICES
{
  key ConditionRecord,
      @Semantics.amount.currencyCode: 'ConditionRateValueUnit'
      ConditionRateValue,
      ConditionRateValueUnit,
      @ObjectModel.text.element: [ 'SalesOrganizationName' ]
      SalesOrganization,
      SalesOrganizationName,
      @ObjectModel.text.element: [ 'DistributionChannelName' ]
      DistributionChannel,
      DistributionChannelName,
      @ObjectModel.text.element: [ 'ProductName' ]
      Material,
      ProductName,
      @ObjectModel.text.element: [ 'BrandName' ]
      Brand,
      BrandName,

      @Semantics.amount.currencyCode : 'PurchPrcCurrency'
      PurchPrice,
      PurchPrcCurrency,

      @Semantics.amount.currencyCode : 'Currency'
      MKPAmount,
      Currency,
      CreatedByUser,
      LastChangeDateTime
}
