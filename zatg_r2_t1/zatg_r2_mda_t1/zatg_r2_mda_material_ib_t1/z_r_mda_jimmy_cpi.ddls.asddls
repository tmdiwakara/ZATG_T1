@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for Jimmy CPI'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_MDA_JIMMY_CPI
  as select from Z_I_MDA_JIMMY_CPI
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
