@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Non Sellable Quantity'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_STK_NONSELL
  as select distinct from Z_I_PTP_CDS_MKOL as SpecialStock
{
  key SpecialStock.matnr,
  key SpecialStock.werks,
  key SpecialStock.lifnr,
      SpecialStock.MaterialBaseUnit,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      sum( SpecialStock.slabs + SpecialStock.sinsm - SpecialStock.sspem ) as Non_Sellable_Qty
}
where
  (
    SpecialStock.lgort = 'OD01'
  )
group by
  SpecialStock.matnr,
  SpecialStock.werks,
  SpecialStock.lifnr,
  SpecialStock.MaterialBaseUnit
