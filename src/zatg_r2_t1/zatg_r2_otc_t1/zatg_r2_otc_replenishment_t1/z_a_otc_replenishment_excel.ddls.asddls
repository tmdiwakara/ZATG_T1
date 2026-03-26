@EndUserText.label: 'Abstract view for replenishment excel read'
define abstract entity Z_A_OTC_REPLENISHMENT_EXCEL
{
  @EndUserText.label  : 'Store ID'
  Store_ID            : abap.char(4);

  @EndUserText.label  : 'Varriant material number'
  Variant_Material    : abap.char(18);

  @EndUserText.label  : 'Plant-Specific Material Status'
  Material_Status     : abap.char(2);

  @EndUserText.label  : 'Purchasing Group'
  PurGrp              : abap.char(3);

  @EndUserText.label  : 'Unit of issue'
  UnitofIssue         : abap.unit( 3 );

  @EndUserText.label  : 'RP Type'
  RP_Type             : abap.char(2);

  @EndUserText.label  : 'MRP Controller'
  MRPController       : abap.char(3);

  @EndUserText.label  : 'Planned Delivery Time in Days'
  PlanDeliveryDay     : abap.dec( 3, 0 );

  @EndUserText.label  : 'Period Indicator'
  PeriodInd           : abap.char( 1 );

  @EndUserText.label  : 'Lot Sizing Procedure Materials Planning'
  LotSize_Proc        : abap.char( 2 );

  @EndUserText.label  : 'Special procurement type '
  SpecialProcureType  : abap.char( 2 );

  @EndUserText.label  : 'Reorder point'
  Reorder_Point       : abap.int4;

  @EndUserText.label  : 'Safety stock'
  Safety_Stock        : abap.int4;

  @EndUserText.label  : 'Checking Group for Availability Check'
  GroupAvailCheck     : abap.char( 2 );

  @EndUserText.label  : 'Source of Supply '
  SrcofSupply         : abap.char( 1 );

  @EndUserText.label  : 'Indicator:"auto purchase order allowed'
  IndiAutoPOAllow     : abap.char( 1 );

  @EndUserText.label  : 'Indicator: Source list requirement'
  IndSrcList          : abap.char( 1 );

  @EndUserText.label  : 'Consumption mode'
  ConsumptionMode     : abap.char( 1 );

  @EndUserText.label  : 'Consumption period: backward'
  ConsumptionPerBack  : abap.numc( 3 );

  @EndUserText.label  : 'Consumption period: forward'
  ConsumptionPerFor   : abap.numc( 3 );

  @EndUserText.label  : 'MRP Group'
  MRPGrp              : abap.char( 4 );

  @EndUserText.label  : 'Negative stocks allowed in plant '
  NegStockAllow       : abap.char( 1 );

  @EndUserText.label  : 'Planning Cycle'
  PlanCycle           : abap.char( 3 );

  @EndUserText.label  : 'Rounding Profile'
  RoundingProfile     : abap.char( 4 );

  @EndUserText.label  : 'Planning Strategy Group'
  PlanStrategyGrp     : abap.char( 2 );

  @EndUserText.label  : 'Distributi profile of material in plant'
  DistributionProfile : abap.char( 3 );

  @EndUserText.label  : 'Target stock'
  Target_Stock        : abap.int4;

  @EndUserText.label  : 'Minimum target stock'
  Min_Target_Stock    : abap.int4;

  @EndUserText.label  : 'Maximum target stock'
  Max_Target_Stock    : abap.int4;
  
  @EndUserText.label  : 'Target range of coverage'
  Target_Range        : abap.int4;
}
