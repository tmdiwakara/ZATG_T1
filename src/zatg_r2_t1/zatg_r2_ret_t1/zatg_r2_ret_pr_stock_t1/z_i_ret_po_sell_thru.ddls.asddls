@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PO Sell Through %'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity Z_I_RET_PO_SELL_THRU

  as select from I_ProductPlantBasic as ProductPlant

  association [1] to Z_I_RET_PO_SELL_THRU_SALES     as Sales        on  ProductPlant.Product = Sales.Material
                                                                    and ProductPlant.Plant   = Sales.Plant

  association [1] to Z_I_RET_PO_SELL_THRU_STORE_SOH as StoreStock   on  ProductPlant.Product = StoreStock.Material
                                                                    and ProductPlant.Plant   = StoreStock.Plant

  association [1] to Z_I_RET_PO_SELL_THRU_TRANSIT   as StoInTransit on  ProductPlant.Product = StoInTransit.Material
                                                                    and ProductPlant.Plant   = StoInTransit.Plant

{
  key ProductPlant.Product,
  key ProductPlant.Plant,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      cast((Sales.Quantity / (Sales.Quantity + StoreStock.Quantity + StoInTransit.Quantity)) as abap.quan(13,3)) as SellThru,
      Sales.BaseUnit
}
