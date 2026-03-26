@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Jimmy CPI'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_MDA_JIMMY_CPI
  provider contract transactional_query
  as projection on Z_R_MDA_JIMMY_CPI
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
      CategoryType,
      SizeCountry,

      ExoticSkin,

      Designer,
      HeelHeight,
      HeelStyle,

      JimmyExclusive,
      HSCode,
      COO,
      Barcode,
      CountryOfOrigin
}
