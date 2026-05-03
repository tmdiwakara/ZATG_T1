@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for Article region flag'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_OTC_DIGI_ART_RG
  as select from zotc_digi_art_rg
{
  key matnr             as Matnr,
      region_uae        as RegionUae,
      region_sar        as RegionSar,
      region_kwt        as RegionKwt,
      blm_ounass        as BlmOunass,
      blm_ounass_mono   as BlmOunassMono,
      @Semantics.user.lastChangedBy : true
      last_changed_by   as LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt : true
      last_changed_date as LastChangedDate
}
