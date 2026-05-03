@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Offer Location'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_RET_OFFERLOCATION
  as select from zrtl_offer_loc
{
  key zevent_id as EventID,
  key zversion  as VersionID,
  key offerid   as OfferID,
  key zloc      as Location
}
