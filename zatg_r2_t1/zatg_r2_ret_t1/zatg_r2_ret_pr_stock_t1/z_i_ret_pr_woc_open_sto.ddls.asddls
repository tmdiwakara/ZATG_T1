@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Open STO Quantity'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity Z_I_RET_PR_WOC_OPEN_STO
  as select from I_PurchaseOrderItemAPI01  as PurchaseItem

    inner join   I_PurOrdScheduleLineAPI01 as Scheduleline on  PurchaseItem.PurchaseOrder     = Scheduleline.PurchaseOrder
                                                           and PurchaseItem.PurchaseOrderItem = Scheduleline.PurchaseOrderItem

{
  key PurchaseItem.Material,
  key PurchaseItem.Plant,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      cast( sum(Scheduleline.ScheduleLineOrderQuantity - Scheduleline.RoughGoodsReceiptQty)  as abap.quan(13,3) ) as Quantity,
      cast('' as abap.unit(3))                                                        as BaseUnit
}
where
      PurchaseItem.IsCompletelyDelivered          <> 'X'
  and PurchaseItem.PurchasingDocumentDeletionCode <> 'X'
group by
  PurchaseItem.Material,
  PurchaseItem.Plant;
