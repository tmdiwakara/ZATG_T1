@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Quantity determination for Stk cal'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_DIGI_QUANTITY_CALC
  as select from    Z_I_OTC_DIGI_CALCULATION as Calculation
    inner join I_SalesDocumentItem      as SalesDoc on(
      Calculation.PhysicalStockLoc      = SalesDoc.Plant
      and Calculation.DigitalTradingLoc = SalesDoc.ZZ1_DIGILOC_SDI
      and Calculation.Material          = SalesDoc.Material
    )
{
  Calculation.Website,
  Calculation.DigitalTradingLoc,
  Calculation.PhysicalStockLoc,
  Calculation.Material,
  Calculation.uae,
  Calculation.kwt,
  Calculation.sar,
  Calculation.BlmOunassMono,
  Calculation.BlmOunass,
  Calculation.LastChangedDate,
  @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
  SalesDoc.OrderQuantity,
  SalesDoc.OrderQuantityUnit,
  SalesDoc.CreationDate,
  SalesDoc.ZZ1_DIGILOC_SDI
}
where
  // Filter conditions for sales document items
  (
       SalesDoc.SalesPromotion          is null
    or SalesDoc.SalesPromotion          =  ''
  )
  and(
       SalesDoc.ZZ1_PROID_SDI           is null
    or SalesDoc.ZZ1_PROID_SDI           =  ''
  )
  and  SalesDoc.ZZ1_DIGILOC_SDI         is not null
  and  SalesDoc.ZZ1_DIGILOC_SDI         <> ''
  and  SalesDoc.SalesDocumentRjcnReason is initial
