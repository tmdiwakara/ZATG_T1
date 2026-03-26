@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface view to calculate stocks'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_DIGI_CALCULATION
  as select distinct from Z_R_OTC_DIGI_PSITES as WebsiteLoc
    inner join            Z_R_OTC_DIGI_ART_RG as ArticleFlags on(
      // Region match condition (UAE OR KWT OR SAR)
      (
        (
          WebsiteLoc.RegionUae         = ArticleFlags.RegionUae
          and WebsiteLoc.RegionUae     = 'Y'
        )
        or(
          WebsiteLoc.RegionKwt         = ArticleFlags.RegionKwt
          and WebsiteLoc.RegionKwt     = 'Y'
        )
        or(
          WebsiteLoc.RegionSar         = ArticleFlags.RegionSar
          and WebsiteLoc.RegionSar     = 'Y'
        )
      )

      and(
        (
          WebsiteLoc.BlmOunass         = ArticleFlags.BlmOunass
          and WebsiteLoc.BlmOunass     = 'Y'
        )
        or(
          WebsiteLoc.BlmOunassMono     = ArticleFlags.BlmOunassMono
          and WebsiteLoc.BlmOunassMono = 'Y'
        )
      )
    )
{
  WebsiteLoc.Website,
  WebsiteLoc.DigitalTradingLoc,
  WebsiteLoc.PhysicalStockLoc,
  ArticleFlags.Matnr       as Material,
  WebsiteLoc.RegionUae     as uae,
  WebsiteLoc.RegionKwt     as kwt,
  WebsiteLoc.RegionSar     as sar,
  ArticleFlags.BlmOunass     as BlmOunass,
  ArticleFlags.BlmOunassMono as BlmOunassMono,
  ArticleFlags.LastChangedDate as LastChangedDate
}
where
  (
    (
          WebsiteLoc.RegionUae       = 'Y'
      and ArticleFlags.RegionUae     = 'Y'
    )
    or(
          WebsiteLoc.RegionKwt       = 'Y'
      and ArticleFlags.RegionKwt     = 'Y'
    )
    or(
          WebsiteLoc.RegionSar       = 'Y'
      and ArticleFlags.RegionSar     = 'Y'
    )
  )
  // AND ensure at least one brand condition is met (BA OR CO)
  and(
    (
          WebsiteLoc.BlmOunass       = 'Y'
      and ArticleFlags.BlmOunass     = 'Y'
    )
    or(
          WebsiteLoc.BlmOunassMono   = 'Y'
      and ArticleFlags.BlmOunassMono = 'Y'
    )
  )
