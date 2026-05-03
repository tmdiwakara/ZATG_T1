/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_C_OTC_ORD_SEARCH---------------------------------------------*
*CDS Description : Consumption view for order search-----------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251217     | DS4K908437       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for order search'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_ORD_SEARCH
  provider contract transactional_query
  as projection on Z_R_OTC_ORD_SEARCH
{
  key SalesDocument,
      CustomerReference,
      PurchaseOrderByCustomer,
      SalesDocumentType,
      OverallTotalDeliveryStatus,
      SiteLanguage,
      Source,
      TransactionCurrency,
      OrderToken,
      OrderTotal,
      CreationDate,
      CreationTime,
      LastChangeDate,
      OverallSDProcessStatus,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      TotalNetAmount,
      CustomerID,
      CustomerEmail,
      CustomerName1,
      CustomerName2,
      CustomerName3,
      CustomerName4,
      ShippingName1,
      ShippingName2,
      ShippingName3,
      ShippingName4,
      ShippingStreet,
      ShippingStreetPrefixName1,
      ShippingStreetPrefixName2,
      ShippingDistrict,
      ShippingCity,
      ShippingCountry,
      BillingPhoneNumber,
      ProductSubTotal,
      AmberPoints,

      _Shipments,
      _ProductItems,
      _ShippingItems,
      _ProductItemsWithBundle,
      _PaymentInstruments,
      _ReturnItems,
      _Cancellations,
      _Items,
      _CancelledCreditMemos,
      _ReturnCreditMemos : redirected to composition child Z_C_OTC_ORD_SEARCH_RET_CRMEMOS,
      _Invoices
}
