  @AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view - digital stock calc'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_OTC_DIGI_CALCULATION as select from Z_I_OTC_DIGI_CALCULATION
{
    Website,
    DigitalTradingLoc,
    PhysicalStockLoc,
    Material,
    uae,
    kwt,
    sar,
    BlmOunass,
    BlmOunassMono
}
