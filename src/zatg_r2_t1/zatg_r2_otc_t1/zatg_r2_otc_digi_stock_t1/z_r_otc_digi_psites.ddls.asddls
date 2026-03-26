@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for digital sharing location'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: {
    serviceQuality: #A,
    sizeCategory: #XXL,
    dataClass: #TRANSACTIONAL
}
define root view entity Z_R_OTC_DIGI_PSITES
  as select from zotc_digi_psites
{
  key website             as Website,
  key digital_sharing_loc as DigitalTradingLoc,
  key physical_stock_loc  as PhysicalStockLoc,
      region_uae          as RegionUae,
      region_sar          as RegionSar,
      region_kwt          as RegionKwt,
      blm_ounass          as BlmOunass,
      blm_ounass_mono     as BlmOunassMono,
      @Semantics.user.lastChangedBy : true
      last_changed_by     as LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt : true
      last_changed_date   as LastChangedDate
}
