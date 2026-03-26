@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Custom Data Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }
define view entity Z_I_EWM_CUSTOM_ITEM
  as select from    Z_I_EWM_CUSTOMS_ITEM  as _CustomItem

    left outer join I_Plant               as _Plant
      on _CustomItem.Ped = _Plant.Plant

    left outer join Z_I_EWM_PRODUCT_TRADE as _MaterialTrade
      on  _CustomItem.Prod   = _MaterialTrade.Product
      and _Plant.CountryCode = _MaterialTrade.TrdClassfctnNmbrSchm

  association [1] to        Z_I_EWM_PRODUCT_VALUATION as _ProductValuation
    on  $projection.Product              = _ProductValuation.Product
    and $projection.PartyEntitledDispose = _ProductValuation.ValuationArea

  association [1] to        Z_I_EWM_PRODUCT_PLANT     as _ProductPlant
    on  $projection.Product              = _ProductPlant.Product
    and $projection.PartyEntitledDispose = _ProductPlant.Plant

  association [1] to        I_ProductDescription      as _ProductDescription
    on  $projection.Product          = _ProductDescription.Product
    and _ProductDescription.Language = $session.system_language

  association     to parent Z_I_EWM_CUSTOM_HEAD       as _CustomHead
    on  $projection.WarehouseNumber       = _CustomHead.WarehouseNumber
    and $projection.CustomReferenceNumber = _CustomHead.CustomReferenceNumber
    and $projection.CustomReferenceType   = _CustomHead.CustomReferenceType
    and $projection.DutyPaidIndicator     = _CustomHead.DutyPaidIndicator
    and $projection.Product               = _CustomHead.Product
    and $projection.PartyEntitledDispose  = _CustomHead.PartyEntitledDispose
    and $projection.ParentGuid            = _CustomHead.ParentGuid

{
  key _CustomItem.Lgnum                             as WarehouseNumber,
  key _CustomItem.CustRefno                         as CustomReferenceNumber,
  key _CustomItem.CustReftyp                        as CustomReferenceType,
  key _CustomItem.DpInd                             as DutyPaidIndicator,
  key _CustomItem.Prod                              as Product,
  key _CustomItem.Ped                               as PartyEntitledDispose,
  key _CustomItem.ParentGuid                        as ParentGuid,
  key _CustomItem.ItmSeqno                          as ItemSeqno,

      _CustomItem.DelvNum                           as DeliveryNumber,
      _CustomItem.ItemNum                           as ItemNum,
      _CustomItem.Refdoc                            as WarehouseTask,
      _CustomItem.TrnTyp                            as TransactionType,
      cast(_CustomItem.Changedat as abap.dec(15,0)) as ChangedAt,

      @Semantics.quantity.unitOfMeasure: 'Uom'
      _CustomItem.Qty                               as Quantity,

      _CustomItem.Buom                              as Uom,
      _CustomItem.Tu                                as TransportationUnit,
      _CustomItem.Createdby                         as CreatedBy,
      _CustomItem.Changedby                         as ChangedBy,
      _ProductDescription.ProductDescription        as ProductDescription,

      @Semantics.amount.currencyCode: 'Currency'
      _ProductValuation.MovingAveragePrice          as Price,

      _MaterialTrade.TrdClassfctnNmbr               as HsCode,
      _ProductPlant.CountryOfOrigin                 as CountryOrigin,
      cast('' as abap.cuky(5))                      as Currency,

      // Association
      _CustomHead
}
