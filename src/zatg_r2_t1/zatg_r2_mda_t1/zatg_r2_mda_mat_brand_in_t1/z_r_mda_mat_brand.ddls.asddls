@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: '##GENERATED ZTMDA_MAT_BRAND'
define root view entity Z_R_MDA_MAT_BRAND
  as select from Z_I_MDA_MAT_BRAND
{
      //  key Product,
  key SupplierId,
  key VendorProductNumber,
  key ProductStandardID,
  key FileLineItemNo,
  key HeaderVersionNumber,
      Product,
      ProductType,
      CrossPlantStatus,
      CrossPlantStatusValidityDate,
      ProductOldID,
      ProductGroup,
      NetWeight,
      WarehouseStorageCondition,
      MaterialCategory,
      CountryOfOrigin,
      ProdIntlTradeClassification,
      //      ProductStandardID,
      InternationalArticleNumberCat,
      ProductDescription,
      AlternativeUnit,
      QuantityNumerator,
      QuantityDenominator,
      ProductVolume,
      VolumeUnit,
      GrossWeight,
      WeightUnit,
      GlobalTradeItemNumber,
      GlobalTradeItemNumberCategory,
      UnitSpecificProductLength,
      UnitSpecificProductWidth,
      UnitSpecificProductHeight,
      ProductMeasurementUnit,
      BaseUnit,
      ProfitCenter,
      SerialNumberProfile,
      HazardousProduct,
      SalesMeasureUnit,
      ProductHasAttributeID01,
      ProductHasAttributeID02,
      ProductHasAttributeID03,
      ProductHasAttributeID04,
      ProductHasAttributeID05,
      ProductHasAttributeID06,
      ProductHasAttributeID07,
      ProductHasAttributeID08,
      ProductHasAttributeID09,
      ProductHasAttributeID10,
      SizeConversionId,
      BrandID,
      SeasonYear,
      Season,
      Collection_,
      Theme,
      FashionAttribute1,
      FashionAttribute2,
      FashionAttribute3,
      ClassificationDataAttribute1,
      ClassificationDataAttribute2,
      ClassificationDataAttribute3,
      ClassificationDataAttribute4,
      ClassificationDataAttribute5,
      ColorCharacteristic,
      SizeCharacteristic,
      ColorCharCode,
      SizeCharCode,
      //      VendorProductNumber,
      //      SupplierId,
      CostPrice,
      CurrencyKey,
      PurchasingOrganisation,
      ProcessingStatus,
      ProcessingStatusText,
      ProcesseDate,
      ProcessedTime,
      HeaderDateandTime,
      //      HeaderVersionNumber,
      //      FileLineItemNo,
      GenericMaterialNumber,
      ConfigurationClass,
      ConfigurationClassType,
      AtiColorCharacteristic,
      AtiSizeCharacteristic,
      AtiColorCharCode,
      ATISizeCharCode,
      AtiVpn,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt,
      case
      when ( ProductOldID is null or ProductOldID is initial ) then '2'
      else ''
      end as CritiProductOldID,
      case
      when ( CountryOfOrigin is null or CountryOfOrigin is initial ) then '2'
      else ''
      end as CritiCountryOfOrigin,
      case
      when ( ProductGroup is null or ProductGroup is initial ) then '2'
      else ''
      end as CritiProductGroup,
      case
      when ( MaterialCategory is null or MaterialCategory is initial ) then '2'
      else ''
      end as CritiMaterialCategory,
      case
      when ( ProdIntlTradeClassification is null or ProdIntlTradeClassification is initial ) then '2'
      else ''
      end as CritiProdIntlTradeClassi,
      case
      when ( ProductStandardID is null or ProductStandardID is initial ) then '2'
      else ''
      end as CritiProductStandardID,
      case
      when ( InternationalArticleNumberCat is null or InternationalArticleNumberCat is initial ) then '2'
      else ''
      end as CritiInternationalArticleNum,
      case
      when ( ProductDescription is null or ProductDescription is initial ) then '2'
      else ''
      end as CritiProductDescription,
      case
      when ( BaseUnit is null or BaseUnit is initial ) then '2'
      else ''
      end as CritiBaseUnit,
      case
      when ( BrandID is null or BrandID is initial ) then '2'
      else ''
      end as CritiBrandID,
      case
      when ( ColorCharacteristic is null or ColorCharacteristic is initial ) then '2'
      else ''
      end as CritiColorCharacteristic,
      case
      when ( SizeCharacteristic is null or SizeCharacteristic is initial ) then '2'
      else ''
      end as CritiSizeCharacteristic,
      case
      when ( VendorProductNumber is null or VendorProductNumber is initial ) then '2'
      else ''
      end as CritiVendorProductNumber,
      case
      when ( SupplierId is null or SupplierId is initial ) then '2'
      else ''
      end as CritiSupplierId,
      case
      when ( CostPrice is null or CostPrice is initial ) then '2'
      else ''
      end as CritiCostPrice,
      case
      when ( ConfigurationClass is null or ConfigurationClass is initial ) then '2'
      else ''
      end as CritiConfigurationClass,
      case
      when ( ConfigurationClassType is null or ConfigurationClassType is initial ) then '2'
      else ''
      end as CritiConfigurationClassType
}
