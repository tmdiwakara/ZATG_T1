@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Forecast data from SAP CAR'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_PTP_PIR_FORECAST
  provider contract transactional_query
  as projection on Z_R_PTP_PIR_FORECAST
{
  key Plant,
  key Product,
  key PeriodType,
  key Period,
      @Semantics.quantity.unitOfMeasure : 'UoM'
      PlannedQuantity,
      UoM,
      regenplan,
      scheduling,
      Createdby,
      Createdat,
      Lastchangedby,
      Lastchangedat,

      MRPController,
      MaterialScope,
      PlanningMode,
      Product_P

}
