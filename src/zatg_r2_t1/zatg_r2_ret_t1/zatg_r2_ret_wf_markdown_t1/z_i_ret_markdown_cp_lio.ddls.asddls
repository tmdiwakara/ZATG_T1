@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Complex Promotion Lines on Offer'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_RET_MARKDOWN_CP_LIO
  as select from Z_I_RET_PROMOTION_DIMENSION
{
  key EventID,
  key VersionID,
      count(distinct Value) as LinesonOffer
}
where
  Value is not initial
group by
  EventID,
  VersionID
