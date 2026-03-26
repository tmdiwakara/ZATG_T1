@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for Jimmy CPI'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDA_JIMMY_CPI
  as select from ztmda_jimmy_choo
{
  key zfile_id             as FileName,
  key zline_id             as LineID,
      zdept_id             as DepartmentID,
      zclass_id            as ClassID,
      zsubclass_id         as SubclassID,
      zativpn              as VPN,
      zcolor_group         as ColorGroup,
      zsize_group          as SizeGroup,
      zcolor               as ColorID,
      zsize                as SizeID,
      zven_fabric          as VendorFabric,
      zven_color           as VendorColor,

      zitem_description    as ItemDescription,
      zfsh_season          as SeasonCode,
      zfsh_collection      as PhaseID,

      zticket_type         as TicketTypeID,
      zlocation            as LocationID,

      zolor_characteristic as ColorCharacteristic,
      zsize_characteristic as SizeCharacteristic,
      zvendor_product_num  as VendorProductNumber,
      zsupplier_id         as SupplierId,
      @Semantics.amount.currencyCode : 'CurrencyKey'
      zcost_price          as CostPrice,
      zwaers               as CurrencyKey,
      zbrand               as Brand,


      zjc_collection       as JimmyChooCollection,
      zjc_classification   as JimmyChooClassification,
      zstyle               as Style,
      zmat_id              as MaterialID,
      zcat_type            as CategoryType,
      zcountry_size        as SizeCountry,

      zxotic_skin          as ExoticSkin,

      zdesigner            as Designer,
      zhealh               as HeelHeight,
      zheals               as HeelStyle,

      zexclusive           as JimmyExclusive,
      zccngn               as HSCode,
      zwherl               as COO,
      zbarcode             as Barcode,
      zcountry_origin      as CountryOfOrigin

}
