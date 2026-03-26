@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Forecast data from SAP CAR'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_PTP_PIR_FORECAST
  as select from zpir_forecast
{
  key werks         as Plant,
  key matnr         as Product,
  key entli         as PeriodType,
  key perxx         as Period,
      @Semantics.quantity.unitOfMeasure : 'UoM'
      menge         as PlannedQuantity,
      meins         as UoM,
      regenplan     as regenplan,
      scheduling   as scheduling,      
      createdby     as Createdby,
      createdat     as Createdat,
      lastchangedby as Lastchangedby,
      lastchangedat as Lastchangedat
}
