@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PO AWSR Total Sale Quantity'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity Z_I_RET_PO_AWSR_TOT_SALE_QTY
  as select from I_MaterialDocumentItem_2 as MaterialDoc

    inner join   Z_I_CA_PARAMETER         as Parameter on  MaterialDoc.GoodsMovementType = Parameter.PropertyVal1
                                                       and Parameter.RicefID             = 'RTL_E0040'
                                                       and Parameter.ActionCode          = 'PO_APPR_AWSR'
                                                       and Parameter.PropName1           = 'MOVEMENT_TYPE'

{
  key MaterialDoc.Material,
  key MaterialDoc.Plant,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      sum(cast( MaterialDoc.QuantityInBaseUnit as abap.quan(13,2) ) ) as Quantity,
      min(MaterialDoc.PostingDate)        as FirstPostingDate,
      cast('' as abap.unit(3))            as BaseUnit
}
group by
  MaterialDoc.Material,
  MaterialDoc.Plant;
