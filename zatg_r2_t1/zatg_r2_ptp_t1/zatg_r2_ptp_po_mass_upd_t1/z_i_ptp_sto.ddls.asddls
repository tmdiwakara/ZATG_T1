@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.usageType:{
  serviceQuality: #B,
  sizeCategory: #L,
  dataClass: #TRANSACTIONAL
}
@EndUserText.label: 'Interface View for STO Mass Upload'
@Metadata.allowExtensions: true
define root view entity Z_I_PTP_STO
  as select from I_PurchaseOrderAPI01 as PO
  inner join I_PurchaseOrderItemAPI01 as POItem
    on PO.PurchaseOrder = POItem.PurchaseOrder
{
      // Key fields
      @EndUserText.label: 'Purchase Order'
  key PO.PurchaseOrder,
      
      @EndUserText.label: 'Item Number'
  key POItem.PurchaseOrderItem,
      
      // Excel Template Fields - Header Level
      @EndUserText.label: 'Document Type'
      PO.PurchaseOrderType,
      
      @EndUserText.label: 'Purchasing Organization'
      PO.PurchasingOrganization,
      
      @EndUserText.label: 'Purchasing Group'
      PO.PurchasingGroup,
      
      @EndUserText.label: 'Supplying Plant'
      PO.SupplyingPlant,
      
      @EndUserText.label: 'Company Code'
      PO.CompanyCode,
      
      // Excel Template Fields - Item Level
      @EndUserText.label: 'Receiving Plant'
      POItem.Plant as ReceivingPlant,
      
      @EndUserText.label: 'Material'
      POItem.Material,
      
      @EndUserText.label: 'Order Quantity'
      POItem.OrderQuantity,
      
      POItem.PurchaseOrderQuantityUnit,
      
      @EndUserText.label: 'Order Unit'
      POItem.OrderPriceUnit,
      
      @EndUserText.label: 'Item Category'
      POItem.PurchaseOrderItemCategory,
      
      @EndUserText.label: 'Supplier Number'
      PO.Supplier,
      
      @EndUserText.label: 'Return STO'
      POItem.IsReturnsItem,
     
      
      @EndUserText.label: 'PO Date'
      PO.PurchaseOrderDate,
      
      @EndUserText.label: 'Material Description'
      POItem.PurchaseOrderItemText,
      
      // Delivery Date - field needs to be verified from I_PurchaseOrderItemTP
      // POItem.ScheduleLineDeliveryDate,
      
      @EndUserText.label: 'Net Price'
      POItem.NetPriceAmount,
      
      @EndUserText.label: 'Currency'
      POItem.DocumentCurrency,
      
      @EndUserText.label: 'PO Status'
      PO.PurchasingProcessingStatus,
      
      @EndUserText.label: 'Created By'
      PO.CreatedByUser,
      
      @EndUserText.label: 'Created On'
      PO.CreationDate,
      
      POItem.ZZ1_VENDOR_EKPO_PDI as SupplierNumber
}
where
  // Filter for STO document types only
  (
       PO.PurchaseOrderType = 'ZUB'  // Intra-Company STO
    or PO.PurchaseOrderType = 'ZINT' // Inter-Company STO
    or PO.PurchaseOrderType = 'ZRIR' // Intra-Company Return STO
    or PO.PurchaseOrderType = 'ZRIN' // Inter-Company Return STO
  )
