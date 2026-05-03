@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'STO in Transit Stock Quantity'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity Z_I_RET_PR_WOC_IN_TRANSIT
  as select from I_MaterialDocumentItem_2 as MaterialDoc

    inner join   Z_I_CA_PARAMETER         as Parameter on  MaterialDoc.GoodsMovementType = Parameter.PropertyVal1
                                                       and Parameter.RicefID             = 'RTL_E0040'
                                                       and Parameter.ActionCode          = 'PR_APPR_WOC'
                                                       and Parameter.PropName1           = 'MOVEMENT_TYPE'

{
  key MaterialDoc.Material,
  key MaterialDoc.Plant,
 
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      sum(cast( MaterialDoc.QuantityInBaseUnit as abap.dec(13,3) ) ) as Quantity,
      cast('' as abap.unit(3)) as BaseUnit
}
group by
  MaterialDoc.Material,
  MaterialDoc.Plant;
