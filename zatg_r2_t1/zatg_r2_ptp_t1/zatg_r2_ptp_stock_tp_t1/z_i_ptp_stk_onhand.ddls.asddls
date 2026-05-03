@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Stock On Hand Information'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_STK_ONHAND
  as select distinct from Z_I_PTP_CDS_MKOL as SpecialStock
{
  key SpecialStock.matnr,
  key SpecialStock.werks,
  key SpecialStock.lifnr,
      SpecialStock.MaterialBaseUnit,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      sum( SpecialStock.slabs + SpecialStock.sinsm - SpecialStock.sspem ) as Stock_On_Hand
}
where
  (
       SpecialStock.lgort = 'MS01'
    or SpecialStock.lgort = 'SD01'
    or SpecialStock.lgort = 'DS01'
    or SpecialStock.lgort = 'OD01'
    or SpecialStock.lgort = 'RD01'
  )

group by
  SpecialStock.matnr,
  SpecialStock.werks,
  SpecialStock.lifnr,
  SpecialStock.MaterialBaseUnit
