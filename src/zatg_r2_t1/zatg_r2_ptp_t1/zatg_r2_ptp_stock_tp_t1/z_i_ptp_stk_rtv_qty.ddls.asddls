@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RTV Quantity Information'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_STK_RTV_QTY
  as select distinct from I_DeliveryDocument     as Header

    inner join            I_DeliveryDocumentItem as Item on(
      Item.DeliveryDocument = Header.DeliveryDocument
    )
{
  key Header.DeliveryDocument,
  key Item.DeliveryDocumentItem,
      Item.Plant,
      Item.Material,
      Item.DeliveryQuantityUnit,
      Header.ShipToParty, //Addition as part of FUT Defect#559 on 17.09.2025 by Zuber
      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      sum( Item.ActualDeliveryQuantity ) as RTV_QTY
}
where
  (
      Header.DeliveryDocumentType =  'ZRL'
  )
  and Item.GoodsMovementStatus    <> 'C'
//and Item.InventorySpecialStockType =  'K'   //Commented as part of FUT Defect#559 on 17.09.2025 by Zuber

group by
  Header.DeliveryDocument,
  Item.DeliveryDocumentItem,
  Item.Material,
  Item.Plant,
  Header.ShipToParty, //Addition as part of FUT Defect#559 on 17.09.2025 by Zuber
  Item.DeliveryQuantityUnit
