@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Total Committed Quantity in PR''s'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity Z_I_RET_PR_SELL_SSOH_QTY
  as select from I_PurchaseRequisitionItemAPI01

{
  key Material,
  key Plant,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      sum(RequestedQuantity)   as Quantity,
      cast('' as abap.unit(3)) as BaseUnit
}

group by
  Material,
  Plant;
