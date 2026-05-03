@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Jimmy Choo'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_MDA_JIMMY_CHOO
  provider contract transactional_query
  as projection on Z_R_MDA_JIMMY_CHOO
{
  key FileName,
  key LineID,
      DepartmentID,
      ClassID,
      SubclassID,
      VPN,
      ColorGroup,
      SizeGroup,
      ColorID,
      SizeID,
      VendorFabric,
      VendorColor,

      ItemDescription,
      SeasonCode,
      PhaseID,

      TicketTypeID,
      LocationID,

      ColorCharacteristic,
      SizeCharacteristic,
      VendorProductNumber,
      SupplierId,
      @Semantics.amount.currencyCode : 'CurrencyKey'
      CostPrice,
      CurrencyKey,
      Brand,

      JimmyChooCollection,
      JimmyChooClassification,
      Style,
      MaterialID,
      VariantMaterialNumber,
      CategoryType,
      SizeCountry,

      ExoticSkin,

      Designer,
      HeelHeight,
      HeelStyle,

      JimmyExclusive,
      HSCode,
      COO,

      Mandatory,
      ChangeRequestNumber,
      ChangeRequestStatus,
      ProcessingType,
      InternalColorNo,
      InternalSizeNo,
      TempMaterialID,
      NewMaterialID,
      Barcode,
      CountryOfOrigin,
      @ObjectModel.text.element: [ 'CreatedByName' ]
      CreatedBy,
      CreatedByName,
      CreatedAt,
      @ObjectModel.text.element: [ 'LastChangedByName' ]
      LastChangedBy,
      LastChangedByName,
      LastChangedAt,
      LocalLastChangedAt,
      CritiDepartmentID,
      CritiClassID,
      CritiSubclassID,
      CritiVPN,
      CritiColorGroup,
      CritiSizeGroup,
      CritiColorID,
      CritiSizeID,
      CritiVendorFabric,
      CritiVendorColor,
      CritiTicketTypeID,
      CritiLocationID,
      CritiStyle,
      CritiMaterialID,
      CritiCategoryType,
      CritiSizeCountry
}
