@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR Approval Total Quantity'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity Z_I_RET_PR_TOT_QTY
  as select from I_PurchaseRequisitionItemAPI01

{
  Material,
  Plant,

  @Semantics.quantity.unitOfMeasure: 'BaseUnit'
  sum(RequestedQuantity)   as Quantity,
  cast('' as abap.unit(3)) as BaseUnit
}
group by Material,
         Plant;
