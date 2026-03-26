@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for Article region brand'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_OTC_DIGI_ART_RG
  provider contract transactional_query
  as projection on Z_R_OTC_DIGI_ART_RG
{
  key Matnr,
      RegionUae,
      RegionSar,
      RegionKwt,
      BlmOunassMono,
      BlmOunass,
      @Semantics.user.lastChangedBy : true
      LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt : true
      LastChangedDate
}
