/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_PTP_PO  -------------------------------------------------*
*CDS Description : Purchase Order Root View -----------------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251024     | DS4K905788        --*
*Description : Root view for  mass upload/download --------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.usageType:{
  serviceQuality: #A,
  sizeCategory: #L,
  dataClass: #TRANSACTIONAL
}
@EndUserText.label: 'Re-Order Purchase Order Root View' 
@Metadata.allowExtensions: true
define root view entity Z_I_PTP_REORDER_PO
  as select from I_PurchaseOrderAPI01 as PO
  inner join I_PurchaseOrderItemAPI01 as POItem
    on PO.PurchaseOrder = POItem.PurchaseOrder
  left outer join I_Product as Product
    on POItem.Material = Product.Product
  left outer join I_ProductPlantBasic as ProductPlant
    on  POItem.Material = ProductPlant.Product
    and POItem.Plant    = ProductPlant.Plant
{
      // Key fields
      @EndUserText.label: 'Purchase Order'
  key PO.PurchaseOrder,
      
      @EndUserText.label: 'Item Number'
  key POItem.PurchaseOrderItem,
      
      // Excel Template Fields - Header Level
      @EndUserText.label: 'Document Type'
      PO.PurchaseOrderType,
      
      @EndUserText.label: 'Vendor'
      PO.Supplier,
      
      @EndUserText.label: 'Purchasing Organization'
      PO.PurchasingOrganization,
      
      @EndUserText.label: 'Purchasing Group'
      PO.PurchasingGroup,
      
      @EndUserText.label: 'Company Code'
      PO.CompanyCode,
      
      // Excel Template Fields - Item Level
      @EndUserText.label: 'Plant'
      POItem.Plant,
      
      @EndUserText.label: 'Material'
      POItem.Material,
      
      @EndUserText.label: 'Material Type'
      Product.ProductType as ProductType,
      
      @EndUserText.label: 'Brand'
      Product.Brand as Brand,
      
      @EndUserText.label: 'Country of Origin'
      ProductPlant.CountryOfOrigin as CountryOfOrigin,
      
      @EndUserText.label: 'Quantity'
      POItem.OrderQuantity,
      
      @EndUserText.label: 'Order Unit'
      POItem.PurchaseOrderQuantityUnit,
      
      @EndUserText.label: 'Item Category'
      POItem.PurchaseOrderItemCategory,
      
      // Note: Reference PO field to be added via schedule line or custom field
      // POItem.ReferenceDocument as ReferencePO,
      
      // Note: Delivery Date from schedule line - requires association to I_PurOrdScheduleLineAPI01
      // For now, can use PurchaseOrderDate as fallback
      
      @EndUserText.label: 'PO Date'
      PO.PurchaseOrderDate,
      
      @EndUserText.label: 'Material Description'
      POItem.PurchaseOrderItemText,
      
      @EndUserText.label: 'Net Price'
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      POItem.NetPriceAmount,
      
      @EndUserText.label: 'Currency'
      POItem.DocumentCurrency,
      
      @EndUserText.label: 'PO Status'
      PO.PurchasingProcessingStatus,
      
      @EndUserText.label: 'Created By'
      PO.CreatedByUser,
      
      @EndUserText.label: 'Created On'
      PO.CreationDate,
      
      @EndUserText.label: 'Changed By'
      PO.LastChangeDateTime,
      
      // Additional fields for processing
      POItem.AccountAssignmentCategory,
      POItem.MultipleAcctAssgmtDistribution,
      PO.PurchasingDocumentOrigin
}
where
  // Filter for relevant PO document types
  (
       PO.PurchaseOrderType = 'ZNB'  // Standard PO
    or PO.PurchaseOrderType = 'ZNB2' // Return-to-Vendor PO
  )
