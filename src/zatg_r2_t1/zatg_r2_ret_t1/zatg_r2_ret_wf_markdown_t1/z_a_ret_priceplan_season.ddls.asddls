@EndUserText.label: 'Season Data'
define abstract entity Z_A_RET_PRICEPLAN_SEASON
{
  //  PricePlanId : abap.numc( 10 );
  EventId                    : abap.numc( 10 );
  Season                     : abap.char( 10 );
  Phase                      : abap.char( 10 );
  LinesOnOffer               : abap.int4;
  StockUnitsofOffer          : abap.dec( 17, 3 );
  StockCostofOffer           : abap.dec( 11, 2 );
  OriginalRetailofOfferStock : abap.dec( 11, 2 );
  DiscRetailofOfferStock     : abap.dec( 17, 3 );
  AverageDiscount            : abap.dec( 10, 3 );
  OfferMargin                : abap.dec( 17, 3 );
  MinDiscount                : abap.dec( 10, 3 );
  MaxDiscount                : abap.dec( 10, 3 );
  NoofLinesatMaxDiscount     : abap.int4;
  PercentofOfferatMaxDis     : abap.dec( 17, 3 );
  TotalStockCost             : abap.dec( 11, 2 );
  PreOfferRetailStock        : abap.dec( 11, 2 );
  PreOfferStockMargin        : abap.dec( 11, 2 );
  NewRetailStock             : abap.dec( 11, 2 );
  NewStockMargin             : abap.dec( 11, 2 );

  // reference for summary fields
  CurrentPricePrecentage     : abap.dec( 10, 3 );
  InitialPricePrecentage     : abap.dec( 10, 3 );
  ReportingCurrency          : abap.cuky( 5 );
}
