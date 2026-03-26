@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Promotions & Markdown Summary Report'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_RET_PROMO_MARKDOWN_SUMMARY
  as select distinct from Z_I_RET_PROMO_MARKDOWN_SUMMARY
  association [1]    to Z_I_RET_MARKDOWNEVNTHDR        as _Header on  $projection.EventID   = _Header.EventID
                                                                  and $projection.VersionID = _Header.VersionID
  association [1]    to Z_I_RET_MARKDOWNEVNTITM_INDEX  as _Index  on  $projection.EventID   = _Index.EventID
                                                                  and $projection.PricePlan = _Index.PricePlan
  association [0..1] to Z_I_RET_MARKDOWN_COMPLEX_PROMO as _CP     on  $projection.EventID   = _CP.EventID
                                                                  and $projection.VersionID = _CP.VersionID
  association [0..*] to Z_I_RET_OFFERLOCATION          as _Sites  on  $projection.EventID   = _Sites.EventID
                                                                  and $projection.VersionID = _Sites.VersionID
{
  key  EventID,
  key  case
     when _Index.RowIndex is initial or _Index.RowIndex is null then '1'
     else _Index.RowIndex
   end                            as RowIndex,
       PricePlan,
       VersionID,
       _Header.EventType,
       _Header.EventTypeDescription,
       _Header.CreatedBy,
       _Header.CreatedByName,

       case _Header.EventType
        when 'CP' then cast('X' as abap_boolean)
        else cast('' as abap_boolean )
        end                       as IsComplexPromo,

       cast('X' as abap_boolean ) as isVisibleConsolidate,

       case _Header.EventType
        when 'CP' then cast('' as abap_boolean)
        else cast('X' as abap_boolean )
        end                       as isVisibleBrand,

       case _Header.EventType
        when 'CP' then cast('' as abap_boolean)
        else cast('X' as abap_boolean )
        end                       as isVisibleDepth,

       case _Header.EventType
        when 'CP' then cast('' as abap_boolean)
        else cast('X' as abap_boolean )
        end                       as isVisibleSeason,

       //Complex Promotion
       _CP.LinesonOffer,
       @Semantics.quantity.unitOfMeasure: 'BaseUnit'
       _CP.StockUnitsofOffer,
       @Semantics.amount.currencyCode: 'Currency'
       _CP.StockCostofOffer,
       _CP.PromoMechanics,
       _CP.PromoStartDate,
       _CP.PromoEndDate,
       _CP.BaseUnit,
       _CP.Currency,

       _Sites,
       _Header
}
