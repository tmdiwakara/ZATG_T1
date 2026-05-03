@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Promotion diamention values'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_RET_PROMOTION_DIMENSION
  as select from zrtl_offer_prod
{
  key zevent_id             as EventID,
  key zversion              as VersionID,
  key zseq                  as Sequence,
  key zterm_type            as TermType,
  key offerid               as OfferID,
      zdimension            as Dimension,
      zmatnr                as Value,
      cast(zmatnr as matnr) as Material
}
