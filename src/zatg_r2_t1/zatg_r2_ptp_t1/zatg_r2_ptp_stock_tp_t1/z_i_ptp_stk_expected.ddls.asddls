@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Transfer Expected Qty'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_STK_EXPECTED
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
      Item.ZZ1_VENDOR_DLI                as StoreVendor, //Addition as part of FUT Defect#559 on 17.09.2025 by Zuber
      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      sum( Item.ActualDeliveryQuantity ) as TSF_EXPECTED_QTY
}
where
  (
       Header.DeliveryDocumentType    =  'ZNL'
    or Header.DeliveryDocumentType    =  'ZNLC'
  )
  and  Item.GoodsMovementStatus       <> 'C'
  //and  Item.InventorySpecialStockType =  'K'  //Commented as part of FUT Defect#559 on 17.09.2025 by Zuber

group by
  Header.DeliveryDocument,
  Item.DeliveryDocumentItem,
  Item.Material,
  Item.Plant,
  Item.DeliveryQuantityUnit,
  Item.ZZ1_VENDOR_DLI //Addition as part of FUT Defect#559 on 17.09.2025 by Zuber
