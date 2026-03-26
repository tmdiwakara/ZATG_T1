@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Reserved Qty'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_STK_CUST_QTY
  as select distinct from I_DeliveryDocument     as Header

    inner join            I_DeliveryDocumentItem as Item      on(
           Item.DeliveryDocument = Header.DeliveryDocument
         )

  //Begin of Addition as part of FUT Defect#559 on 17.09.2025 by Zuber
    inner join            I_SalesDocumentItem    as SalesItem on(
      SalesItem.SalesDocument         = Item.ReferenceSDDocument
      and SalesItem.SalesDocumentItem = Item.ReferenceSDDocumentItem
    )
  //End of Addition as part of FUT Defect#559 on 17.09.2025 by Zuber

{
  key Header.DeliveryDocument,
  key Item.DeliveryDocumentItem,
      Item.Plant,
      Item.Material,
      Item.DeliveryQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      sum( Item.ActualDeliveryQuantity ) as CUSTOMER_RESV_QTY
}
where
  (
       Header.DeliveryDocumentType =  'ZE01'
    or Header.DeliveryDocumentType =  'ZE21'
    or Header.DeliveryDocumentType =  'ZLO2'
    or Header.DeliveryDocumentType =  'ZLB'
  )
  and  Item.GoodsMovementStatus    <> 'C'
//and  Item.InventorySpecialStockType =  'K'  //Commented as part of FUT Defect#559 on 17.09.2025 by Zuber

group by
  Header.DeliveryDocument,
  Item.DeliveryDocumentItem,
  Item.Material,
  Item.Plant,
  Item.DeliveryQuantityUnit
