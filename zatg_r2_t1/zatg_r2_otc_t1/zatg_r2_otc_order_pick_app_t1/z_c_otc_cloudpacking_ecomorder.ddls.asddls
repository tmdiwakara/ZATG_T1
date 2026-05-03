/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_C_OTC_CLOUDPACKING_ECOMORDER---------------------------------*
*CDS Description : Cons. view for Ecom Order details for Cloud Packing App-*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cons. view for Ecom Order details for Cloud Packing App'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_CLOUDPACKING_ECOMORDER
  provider contract transactional_query
  as projection on Z_R_OTC_CLOUDPACKING_ECOMORDER
{
  key SalesDocument,
  key DeliveryDocument,
      SalesDocumentType,
      SalesOrganization,
      PurchaseOrderByCustomer,
      FullfilmentID,
      CreationDate,
      DigitalLocation,
      SiteLanguage,
      SalesDocCustomerGroup,
      CustomerGroupDesc,
      PaymentType,
      CODAmount,
      CODCurrency,
      DeliveryPriorityDesc,
      SalesDocItemCustomerGroup,
      CarrierCode,
      DeliveryPlant,
      PlannedGoodsIssueDate,
      GoodsIssueTime,
      TaxInvoiceNumber,
      TaxInvoiceDate,
      TaxInvoiceTime,
      CustomerFirstName,
      CustomerLastName,
      CustomerPhone,
      CustomerEmail,
      CustomerPOType,
      SalesDocFullCancelled,
      PLTTrading,
      DeliveryZone,
      DeliveryInstructions,
      AWBNumber,
      OrderTotal,
      OrderSubTotal,
      OrderVAT,
      OrderSubtotalTax,
      ShippingCharge,
      CODFee,
      CollectibleAmount,
      Event,

      /* Associations */
      _Delivery,
      _Billing,
      _Item : redirected to composition child Z_C_OTC_CLOUDPACKING_ITEM,
      _ItemVAS,
      _Shipping
}
