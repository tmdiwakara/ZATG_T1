@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Po Approval Total Quantity'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity Z_I_RET_PO_TOT_QTY
  as select from I_PurchaseOrderItemAPI01
{
  key PurchaseOrder,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      sum(OrderQuantity)       as Quantity,
      cast('' as abap.unit(3)) as BaseUnit
}
group by
  PurchaseOrder
