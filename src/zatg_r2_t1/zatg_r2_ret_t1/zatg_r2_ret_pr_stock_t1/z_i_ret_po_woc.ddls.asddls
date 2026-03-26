@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PO Weeks of Cover'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity Z_I_RET_PO_WOC
  as select from I_ProductPlantBasic as ProductPlant

  association [1] to Z_I_RET_PO_WOC_STORE_SOH  as StoreStock   on  ProductPlant.Product = StoreStock.Material
                                                               and ProductPlant.Plant   = StoreStock.Plant

  association [1] to Z_I_RET_PR_WOC_OPEN_STO   as OpenSto      on  ProductPlant.Product = OpenSto.Material
                                                               and ProductPlant.Plant   = OpenSto.Plant

  association [1] to Z_I_RET_PO_WOC_IN_TRANSIT as StoInTransit on  ProductPlant.Product = StoInTransit.Material
                                                               and ProductPlant.Plant   = StoInTransit.Plant

{
  key ProductPlant.Product,
  key ProductPlant.Plant,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      cast( ( StoreStock.Quantity + coalesce( OpenSto.Quantity, 0 ) +
              coalesce( StoInTransit.Quantity, 0 ) ) as abap.quan(13,2 )  ) as Woc,
      cast('' as abap.unit(3))                                              as BaseUnit
}
