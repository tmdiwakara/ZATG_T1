@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Forecast data from SAP CAR'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_PTP_PIR_FORECAST
  as select from Z_I_PTP_PIR_FORECAST
{
  key Plant,
  key Product,
  key PeriodType,
  key Period,
      @Semantics.quantity.unitOfMeasure : 'UoM'
      PlannedQuantity,
      UoM,
      scheduling,
      regenplan,
      Createdby,
      Createdat,
      Lastchangedby,
      Lastchangedat,

      //Filters
      cast('' as dispo)  as MRPController,
      cast('' as zchar1) as MaterialScope,
      ''                 as PlanningMode,
      cast('' as matnr)  as Product_P
}
