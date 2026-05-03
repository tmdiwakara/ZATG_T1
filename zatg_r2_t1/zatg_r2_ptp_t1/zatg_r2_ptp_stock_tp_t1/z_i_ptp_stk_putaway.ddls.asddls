@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Put Away Stock Info'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_STK_PUTAWAY
  as select from Z_I_PTP_CDS_MKOL as SpecialStock
{
  key SpecialStock.matnr,
  key SpecialStock.werks,
  key SpecialStock.lifnr,
      SpecialStock.MaterialBaseUnit,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      SpecialStock.slabs
}
where
  (
    SpecialStock.lgort = 'MS01'
  )
