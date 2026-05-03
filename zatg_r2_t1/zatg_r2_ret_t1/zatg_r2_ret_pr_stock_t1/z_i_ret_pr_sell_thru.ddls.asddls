@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR Sell Through %'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity Z_I_RET_PR_SELL_THRU

  as select from I_ProductPlantBasic as ProductPlant

  association [1] to Z_I_RET_PR_SELL_THRU_SALES     as Sales        on  ProductPlant.Product = Sales.Material
                                                                    and ProductPlant.Plant   = Sales.Plant

  association [1] to Z_I_RET_PR_SELL_THRU_STORE_SOH as StoreStock   on  ProductPlant.Product = StoreStock.Material
                                                                    and ProductPlant.Plant   = StoreStock.Plant

  association [1] to Z_I_RET_PR_SELL_THRU_TRANSIT   as StoInTransit on  ProductPlant.Product = StoInTransit.Material
                                                                    and ProductPlant.Plant   = StoInTransit.Plant

{
  key ProductPlant.Product,
  key ProductPlant.Plant,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      cast( ( Sales.Quantity / ( coalesce( Sales.Quantity , 0 ) + coalesce( StoreStock.Quantity , 0 ) +
              coalesce( StoInTransit.Quantity , 0 )  )  ) as abap.quan(13,3) ) as SellThru,
      Sales.BaseUnit
}
