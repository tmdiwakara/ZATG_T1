@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Promotions & Markdown Summary Report'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_RET_PROMO_MARKDOWN_SUMMARY
  as select from Z_I_RET_MARKDOWNEVNTITM
{
  key EventID,
      PricePlan,
      max(VersionID) as VersionID
}
where
  PricePlan is not initial
group by
  EventID,
  PricePlan

union

select from Z_I_RET_PROMOTION_DIMENSION
{
  key EventID,
      max(cast('' as zwrf_ppw_ppdnr)) as PricePlan,
      max(VersionID)                  as VersionID

}
group by
  EventID
