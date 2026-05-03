@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PO in Transit Stock Quantity'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity Z_I_RET_PO_SELL_THRU_TRANSIT
  as select from I_MaterialDocumentItem_2 as MaterialDoc

    inner join   Z_I_CA_PARAMETER         as Parameter on  MaterialDoc.GoodsMovementType = Parameter.PropertyVal1
                                                       and Parameter.RicefID             = 'RTL_E0040'
                                                       and Parameter.ActionCode          = 'PO_APPR_SELLTHRU_TRANSIT'
                                                       and Parameter.PropName1           = 'MOVEMENT_TYPE'

{
  key MaterialDoc.Material,
  key MaterialDoc.Plant,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      sum(MaterialDoc.QuantityInBaseUnit) as Quantity,
      cast('' as abap.unit(3))            as BaseUnit
}
group by
  MaterialDoc.Material,
  MaterialDoc.Plant;
