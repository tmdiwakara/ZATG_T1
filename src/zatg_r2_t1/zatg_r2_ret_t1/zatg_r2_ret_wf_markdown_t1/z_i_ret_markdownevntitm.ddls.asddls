@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Markdown Event Item'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_RET_MARKDOWNEVNTITM
  as select from zrtl_mark_prm_it
{
  key event_id       as EventID,
  key version_id     as VersionID,
  key zsales_org     as SalesOrganization,
  key zdist_chan     as DistributionChannel,
  key zprice_list    as PriceListType,
  key zmatnr         as Product,
  key zvrkme         as SalesUnit,
  key zwerks         as Plant,
      @Semantics.amount.currencyCode : 'ConditionCurrency'
      zdisc_type     as DiscountType,
      @Semantics.amount.currencyCode : 'ConditionCurrency'
      zdisc_rate     as DiscountRate,
      zcurr          as ConditionCurrency,
      status_code    as StatusCode,
      status_date    as StatusDate,
      zcond_rec      as ConditionRecord,
      zprice_plan    as PricePlan,
      zpromo_id      as PromotionID,
      zpromo_item_no as PromotionItem,
      zpp_offer_id   as OfferID,
      start_date     as StartDate,
      start_time     as StartTime,
      end_date       as EndDate,
      end_time       as EndTime
}
