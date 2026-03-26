@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Store Stock on Hand'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }
define view entity Z_I_RET_PR_SELL_THRU_STORE_SOH
  as select from I_MaterialStock  as MaterialStock

    inner join   Z_I_CA_PARAMETER as Parameter on  MaterialStock.StorageLocation = Parameter.PropertyVal1
                                               and Parameter.RicefID             = 'RTL_E0040'
                                               and Parameter.ActionCode          = 'PR_APPR_SELL_THRU'
                                               and Parameter.PropName1           = 'STORAGE_LOCATION'
{
  key MaterialStock.Material,
  key MaterialStock.Plant,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      sum(cast( MaterialStock.MatlWrhsStkQtyInMatlBaseUnit as abap.quan(13,3) ) ) as Quantity,
      cast('' as abap.unit(3))                                                    as BaseUnit
}

where
  MaterialStock.InventoryStockType = '01'
group by
  MaterialStock.Material,
  MaterialStock.Plant;
