@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for Material Brand'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_I_MDA_MAT_BRAND
  as select from ztmda_mat_brand
{
  key zean11                as ProductStandardID,
  key zidnlf                as VendorProductNumber,
  key zlifnr                as SupplierId,
  key zlineitemno           as FileLineItemNo,
  key zversion              as HeaderVersionNumber,
      zmatnr                as Product,
      zmtart                as ProductType,
      zmstae                as CrossPlantStatus,
      zmstde                as CrossPlantStatusValidityDate,
      zbismt                as ProductOldID,
      zmatkl                as ProductGroup,
      @Semantics.quantity.unitOfMeasure : 'WeightUnit'
      zntgew                as NetWeight,
      zraube                as WarehouseStorageCondition,
      zattyp                as MaterialCategory,
      zwherl                as CountryOfOrigin,
      zccngn                as ProdIntlTradeClassification,
//      zean11                as ProductStandardID,
      znumtp                as InternationalArticleNumberCat,
      zmaktx                as ProductDescription,
      zmeinh                as AlternativeUnit,
      zumrez                as QuantityNumerator,
      zumren                as QuantityDenominator,
      @Semantics.quantity.unitOfMeasure : 'VolumeUnit'
      zvolum                as ProductVolume,
      zvoeh                 as VolumeUnit,
      @Semantics.quantity.unitOfMeasure : 'WeightUnit'
      zbrgew                as GrossWeight,
      zgewei                as WeightUnit,
      zaltean11             as GlobalTradeItemNumber,
      zaltnumtp             as GlobalTradeItemNumberCategory,
      @Semantics.quantity.unitOfMeasure : 'ProductMeasurementUnit'
      zlaeng                as UnitSpecificProductLength,
      @Semantics.quantity.unitOfMeasure : 'ProductMeasurementUnit'
      zbreit                as UnitSpecificProductWidth,
      @Semantics.quantity.unitOfMeasure : 'ProductMeasurementUnit'
      zhoehe                as UnitSpecificProductHeight,
      zmeabm                as ProductMeasurementUnit,
      zmeins                as BaseUnit,
      zprctr                as ProfitCenter,
      zsernp                as SerialNumberProfile,
      zstoff                as HazardousProduct,
      zvrkme                as SalesMeasureUnit,
      zprat1                as ProductHasAttributeID01,
      zprat2                as ProductHasAttributeID02,
      zprat3                as ProductHasAttributeID03,
      zprat4                as ProductHasAttributeID04,
      zprat5                as ProductHasAttributeID05,
      zprat6                as ProductHasAttributeID06,
      zprat7                as ProductHasAttributeID07,
      zprat8                as ProductHasAttributeID08,
      zprat9                as ProductHasAttributeID09,
      zprat10               as ProductHasAttributeID10,
      zfsh_sc_midc          as SizeConversionId,
      zbrand_id             as BrandID,
      zfsh_season_year      as SeasonYear,
      zfsh_season           as Season,
      zfsh_collection       as Collection_,
      zfsh_theme            as Theme,
      zfsh_mg_at1           as FashionAttribute1,
      zfsh_mg_at2           as FashionAttribute2,
      zfsh_mg_at3           as FashionAttribute3,
      zatnam1               as ClassificationDataAttribute1,
      zatnam2               as ClassificationDataAttribute2,
      zatnam3               as ClassificationDataAttribute3,
      zatnam4               as ClassificationDataAttribute4,
      zatnam5               as ClassificationDataAttribute5,
      zcolor                as ColorCharacteristic,
      zsize                 as SizeCharacteristic,
      zcolorcode            as ColorCharCode,
      zsizecode             as SizeCharCode,
//      zidnlf                as VendorProductNumber,
//      zlifnr                as SupplierId,
      @Semantics.amount.currencyCode : 'CurrencyKey'
      znerpr                as CostPrice,
      zwaers                as CurrencyKey,
      zekorg                as PurchasingOrganisation,
      zstatus               as ProcessingStatus,
      zstatus_text          as ProcessingStatusText,
      zprodate              as ProcesseDate,
      zprotime              as ProcessedTime,
      zheaderdt             as HeaderDateandTime,
//      zversion              as HeaderVersionNumber,
//      zlineitemno           as FileLineItemNo,
      zgenericmat           as GenericMaterialNumber,
      zconfigclass          as ConfigurationClass,
      zconfigclasstype      as ConfigurationClassType,
      zaticolor             as AtiColorCharacteristic,
      zatisize              as AtiSizeCharacteristic,
      zaticolorcode         as AtiColorCharCode,
      zatisizecode          as ATISizeCharCode,
      zativpn               as AtiVpn,           
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      last_changed_by       as LastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      last_changed_at       as LastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      local_last_changed_at as LocalLastChangedAt
}
