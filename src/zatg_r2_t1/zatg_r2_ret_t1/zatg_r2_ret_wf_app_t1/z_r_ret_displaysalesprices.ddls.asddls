@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Display Sales Prices'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: {
    serviceQuality: #C,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_R_RET_DISPLAYSALESPRICES
  as select from    I_SlsPrcgConditionRecord  as main
    left outer join Z_I_CONDITIONTABLEPRICING as _A516 on main.ConditionRecord = _A516.ConditionRecordNumber
    left outer join I_Product                 as _Mara on _A516.Material = _Mara.Product
  association [1] to I_SalesOrganization       as _SalesOrg   on $projection.SalesOrganization = _SalesOrg.SalesOrganization
  association [1] to I_DistributionChannel     as _DistChnl   on $projection.DistributionChannel = _DistChnl.DistributionChannel
  association [1] to Z_I_RET_PURPRICE_MATERIAL as _PurchPrice on $projection.ConditionRecord = _PurchPrice.slsprcCondRecNo
  association [1] to Z_I_RET_MARKUPPRC_MAT     as _MrkupPrice on $projection.ConditionRecord = _MrkupPrice.CondRecordNo
{
  key main.ConditionRecord,
      @Semantics.amount.currencyCode: 'ConditionRateValueUnit'
      main.ConditionRateValue,
      main.ConditionRateValueUnit,
      _SalesOrg._Text[1:Language=$session.system_language].SalesOrganizationName,
      @ObjectModel.text.element: [ 'SalesOrganizationName' ]
      _A516.SalesOrganization,
      _DistChnl._Text[1:Language=$session.system_language].DistributionChannelName,
      @ObjectModel.text.element: [ 'DistributionChannelName' ]
      _A516.DistributionChannel,
      _A516.Material,
      _Mara._Text[1: Language=$session.system_language].ProductName,
      @ObjectModel.text.element: [ 'ProductName' ]
      _Mara._BrandText[1:Language=$session.system_language].BrandName,
      @ObjectModel.text.element: [ 'BrandName' ]
      _Mara.Brand,
      @Semantics.amount.currencyCode : 'PurchPrcCurrency'
      _PurchPrice.PurchPrice,
      _PurchPrice.PurchPrcCurrency,

      @Semantics.amount.currencyCode : 'Currency'
      _MrkupPrice.MKPAmount,
      _MrkupPrice.Currency,

      main.CreatedByUser,
      main.LastChangeDateTime
}
