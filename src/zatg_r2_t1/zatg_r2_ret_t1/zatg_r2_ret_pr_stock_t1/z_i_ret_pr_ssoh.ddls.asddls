@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Store Stock on Hand'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity Z_I_RET_PR_SSOH
  as select from I_ProductPlantBasic as ProductPlant

  association [1] to Z_I_RET_PR_STORE_SOH     as StoreStock on  ProductPlant.Product = StoreStock.Material
                                                            and ProductPlant.Plant   = StoreStock.Plant

  association [1] to Z_I_RET_PR_WOC_OPEN_STO  as OpenSto    on  ProductPlant.Product = OpenSto.Material
                                                            and ProductPlant.Plant   = OpenSto.Plant

  association [1] to Z_I_RET_PR_SELL_SSOH_QTY as PrOpenQty  on  ProductPlant.Product = PrOpenQty.Material
                                                            and ProductPlant.Plant   = PrOpenQty.Plant

{
  key ProductPlant.Product,
  key ProductPlant.Plant,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      (StoreStock.Quantity + OpenSto.Quantity + PrOpenQty.Quantity) as Quantity,

      cast('' as abap.unit(3))                                      as BaseUnit
}
