@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PO Approval DC Stock on Hand'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity Z_I_RET_PO_DC_SOH

  as select from I_ProductPlantBasic as ProductPlant

  association [1] to Z_I_RET_PO_DC_STORE_SOH as UnresStock on  UnresStock.Material = $projection.Product
                                                           and UnresStock.Plant    = $projection.Plant

  association [1] to Z_I_RET_PR_TOT_QTY      as PrQty      on  PrQty.Material = $projection.Product
                                                           and PrQty.Plant    = $projection.Plant

  association [1] to Z_I_RET_PR_WOC_OPEN_STO as PoQty      on  PoQty.Material = $projection.Product
                                                           and PoQty.Plant    = $projection.Plant
{
  key Product,
  key Plant,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      (UnresStock.Quantity + PrQty.Quantity + PoQty.Quantity) as DcSoh,
      PoQty.BaseUnit
}
