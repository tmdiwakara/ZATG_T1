@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Custom Data header'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_I_EWM_CUSTOM_HEAD
  as select from    Z_I_EWM_CUSTOMS_PED   as _CustomHead

    left outer join I_Plant               as _Plant
      on _CustomHead.Ped = _Plant.Plant

    left outer join Z_I_EWM_PRODUCT_TRADE as _MaterialTrade
      on  _CustomHead.Prod   = _MaterialTrade.Product
      and _Plant.CountryCode = _MaterialTrade.TrdClassfctnNmbrSchm

  association [1] to    Z_I_EWM_PRODUCT_VALUATION as _ProductValuation
    on  $projection.Product              = _ProductValuation.Product
    and $projection.PartyEntitledDispose = _ProductValuation.ValuationArea

  association [1] to    Z_I_EWM_PRODUCT_PLANT     as _ProductPlant
    on  $projection.Product              = _ProductPlant.Product
    and $projection.PartyEntitledDispose = _ProductPlant.Plant

  association [1] to    I_ProductDescription      as _ProductDescription
    on  $projection.Product          = _ProductDescription.Product
    and _ProductDescription.Language = $session.system_language

  composition [0..*] of Z_I_EWM_CUSTOM_ITEM       as _CustomItem

{
  key _CustomHead.Lgnum                             as WarehouseNumber,
  key _CustomHead.CustRefno                         as CustomReferenceNumber,
  key _CustomHead.CustReftyp                        as CustomReferenceType,
  key _CustomHead.DpInd                             as DutyPaidIndicator,
  key _CustomHead.Prod                              as Product,
  key _CustomHead.Ped                               as PartyEntitledDispose,
  key _CustomHead.ParentGuid                        as ParentGuid,

      _CustomHead.DelvNum                           as DeliveryNumber,
      _CustomHead.Status                            as Status,
      cast(_CustomHead.Createdat as abap.dec(15,0)) as CreatedAt,
      cast(_CustomHead.Changedat as abap.dec(15,0)) as ChangedAt,

      @Semantics.quantity.unitOfMeasure: 'Uom'
      cast(_CustomHead.PlanQty as abap.quan(31,2) ) as PlannedQuantity,

      @Semantics.quantity.unitOfMeasure: 'Uom'
     cast( _CustomHead.RecvQty as abap.quan(31,2) ) as ReceivedQuantity,

      @Semantics.quantity.unitOfMeasure: 'Uom'
      cast(_CustomHead.ShipQty as abap.quan(31,2) ) as ShippedQuantity,

      @Semantics.quantity.unitOfMeasure: 'Uom'
      cast(_CustomHead.AdjQty as abap.quan(31,2) )  as AdjustmentQuantity,

      @Semantics.quantity.unitOfMeasure: 'Uom'
      cast(_CustomHead.AvailQty as abap.quan(31,2) ) as AvailableQuantity,

      _CustomHead.Buom                              as Uom,
      _CustomHead.Createdby                         as CreatedBy,
      _CustomHead.Changedby                         as ChangedBy,
      _ProductDescription.ProductDescription        as ProductDescription,

      @Semantics.amount.currencyCode: 'Currency'
      _ProductValuation.MovingAveragePrice          as Price,

      _MaterialTrade.TrdClassfctnNmbr               as HsCode,
      _ProductPlant.CountryOfOrigin                 as CountryOrigin,
      cast('' as abap.cuky(5))                      as Currency,

      // Association
      _ProductValuation,
      _CustomItem
}
