@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for Jimmy Choo'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_MDA_JIMMY_CHOO
  as select from Z_I_MDA_JIMMY_CHOO
  association [0..*] to Z_CA_I_USERVH as _User on _User.PersonFullName is not initial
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
      @Semantics.user.createdBy: true
      CreatedBy,
      _User[1:UserID=$projection.createdby].PersonFullName     as CreatedByName,
      @Semantics.systemDateTime.createdAt: true
      CreatedAt,
      @Semantics.user.lastChangedBy: true
      LastChangedBy,
      _User[1:UserID=$projection.lastchangedby].PersonFullName as LastChangedByName,
      @Semantics.systemDateTime.lastChangedAt: true
      LastChangedAt,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      LocalLastChangedAt,
      case
      when ( DepartmentID is null or DepartmentID is initial ) then '2'
      else ''
      end                                                      as CritiDepartmentID,
      case
      when ( ClassID is null or ClassID is initial ) then '2'
      else ''
      end                                                      as CritiClassID,
      case
      when ( SubclassID is null or SubclassID is initial ) then '2'
      else ''
      end                                                      as CritiSubclassID,
      case
      when ( VPN is null or VPN is initial ) then '2'
      else ''
      end                                                      as CritiVPN,
      case
      when ( ColorGroup is null or ColorGroup is initial ) then '2'
      else ''
      end                                                      as CritiColorGroup,
      case
      when ( SizeGroup is null or SizeGroup is initial ) then '2'
      else ''
      end                                                      as CritiSizeGroup,
      case
      when ( ColorID is null or ColorID is initial ) then '2'
      else ''
      end                                                      as CritiColorID,
      case
      when ( SizeID is null or SizeID is initial ) then '2'
      else ''
      end                                                      as CritiSizeID,
      case
      when ( VendorFabric is null or VendorFabric is initial ) then '2'
      else ''
      end                                                      as CritiVendorFabric,
      case
      when ( VendorColor is null or VendorColor is initial ) then '2'
      else ''
      end                                                      as CritiVendorColor,
      case
      when ( TicketTypeID is null or TicketTypeID is initial ) then '2'
      else ''
      end                                                      as CritiTicketTypeID,
      case
      when ( LocationID is null or LocationID is initial ) then '2'
      else ''
      end                                                      as CritiLocationID,
      case
      when ( Style is null or Style is initial ) then '2'
      else ''
      end                                                      as CritiStyle,
      case
      when ( MaterialID is null or MaterialID is initial ) then '2'
      else ''
      end                                                      as CritiMaterialID,
      case
      when ( CategoryType is null or CategoryType is initial ) then '2'
      else ''
      end                                                      as CritiCategoryType,
      case
      when ( SizeCountry is null or SizeCountry is initial ) then '2'
      else ''
      end                                                      as CritiSizeCountry
}
