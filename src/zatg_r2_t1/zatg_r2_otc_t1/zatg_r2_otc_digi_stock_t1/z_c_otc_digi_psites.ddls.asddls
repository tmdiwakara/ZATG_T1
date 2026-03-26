@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for Digital sharing stk'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType: {
    serviceQuality: #A,
    sizeCategory: #XXL,
    dataClass: #TRANSACTIONAL
}
define root view entity Z_C_OTC_DIGI_PSITES
  provider contract transactional_query
  as projection on Z_R_OTC_DIGI_PSITES
{
  key Website,
  key DigitalTradingLoc,
  key PhysicalStockLoc,
      RegionUae,
      RegionSar,
      RegionKwt,
      BlmOunass,
      BlmOunassMono,
      @Semantics.user.lastChangedBy : true
      LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt : true
      LastChangedDate
}
