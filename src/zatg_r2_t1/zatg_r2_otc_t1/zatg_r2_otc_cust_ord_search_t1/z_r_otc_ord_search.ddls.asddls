/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_R_OTC_ORD_SEARCH---------------------------------------------*
*CDS Description : Root view for order search------------------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251217     | DS4K908437       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for order search'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_ORD_SEARCH
  as select from I_SalesDocument as SalesDocument

  association [0..1] to Z_I_OTC_ORD_SEARCH_CUSTOMER    as _Customer               on  $projection.SalesDocument = _Customer.SalesDocument
  association [0..*] to Z_I_OTC_ORD_SEARCH_SHIPMENT    as _Shipments              on  $projection.SalesDocument = _Shipments.SalesDocument
  association [0..*] to Z_I_OTC_ORD_SEARCH_ORDER_TOTAL as _OrderTotal             on  $projection.SalesDocument = _OrderTotal.SalesDocument
  association [0..*] to Z_I_OTC_ORD_SEARCH_PROD_ITEMS  as _ProductItems           on  $projection.SalesDocument  =  _ProductItems.SalesDocument
                                                                                  and _ProductItems.ItemCategory <> 'ZTAX'
  association [0..*] to Z_I_OTC_ORD_SEARCH_PROD_ITEMS  as _ShippingItems          on  $projection.SalesDocument   = _ShippingItems.SalesDocument
                                                                                  and _ShippingItems.ItemCategory = 'ZTAX'
  association [0..*] to Z_I_OTC_ORD_SEARCH_PROD_ITEMS  as _ProductItemsWithBundle on  $projection.SalesDocument = _ProductItemsWithBundle.SalesDocument
  association [0..*] to Z_I_OTC_ORD_SEARCH_ORD_PAYMENT as _OrderPayments          on  $projection.SalesDocument = _OrderPayments.SalesDocument
  association [0..*] to Z_I_OTC_ORD_SEARCH_ORD_PAYITM  as _PaymentInstruments     on  $projection.SalesDocument = _PaymentInstruments.SalesDocument
  association [0..*] to Z_I_OTC_ORD_SEARCH_RET_ITEMS   as _ReturnItems            on  $projection.SalesDocument = _ReturnItems.SalesDocument
  association [0..*] to Z_I_OTC_ORD_SEARCH_CANCEL_ITEM as _Cancellations          on  $projection.SalesDocument = _Cancellations.SalesDocument
  association [0..*] to Z_I_OTC_ORD_SEARCH_PROD_ITEMS  as _Items                  on  $projection.SalesDocument = _Items.SalesDocument
  association [0..*] to Z_I_OTC_ORD_SEARCH_CAN_CRMEMOS as _CancelledCreditMemos   on  $projection.SalesDocument = _CancelledCreditMemos.SalesDocument
  association [0..*] to Z_I_OTC_ORD_SEARCH_INVOICES    as _Invoices               on  $projection.SalesDocument = _Invoices.SalesDocument

  composition [0..*] of Z_I_OTC_ORD_SEARCH_RET_CRMEMOS as _ReturnCreditMemos

{
  key SalesDocument.SalesDocument,
      SalesDocument.CustomerReference,
      SalesDocument.PurchaseOrderByCustomer,
      SalesDocument.SalesDocumentType,
      SalesDocument.OverallTotalDeliveryStatus,
      SalesDocument.ZZ1_SITE_LANG_SDH                                                           as SiteLanguage,
      SalesDocument.ZZ1_SOURCE_SDH                                                              as Source,
      SalesDocument.TransactionCurrency,
      SalesDocument.ZZ1_ORDER_TOKEN_SDH                                                         as OrderToken,
      _OrderTotal.TotalConditionAmount                                                          as OrderTotal,
      SalesDocument.CreationDate,
      SalesDocument.CreationTime,
      SalesDocument.LastChangeDate,
      SalesDocument.OverallSDProcessStatus,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      SalesDocument.TotalNetAmount,
      SalesDocument.ZZ1_CustomerID_SDH                                                          as CustomerID,
      _Customer.EmailAddress                                                                    as CustomerEmail,
      SalesDocument._Partner[1: PartnerFunction = 'AG']._OrgNamePostalAddress.AddresseeName1    as CustomerName1,
      SalesDocument._Partner[1: PartnerFunction = 'AG']._OrgNamePostalAddress.AddresseeName2    as CustomerName2,
      SalesDocument._Partner[1: PartnerFunction = 'AG']._OrgNamePostalAddress.AddresseeName3    as CustomerName3,
      SalesDocument._Partner[1: PartnerFunction = 'AG']._OrgNamePostalAddress.AddresseeName4    as CustomerName4,
      SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.AddresseeName1    as ShippingName1,
      SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.AddresseeName2    as ShippingName2,
      SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.AddresseeName3    as ShippingName3,
      SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.AddresseeName4    as ShippingName4,
      SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.StreetName        as ShippingStreet,
      SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.StreetPrefixName1 as ShippingStreetPrefixName1,
      SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.StreetPrefixName2 as ShippingStreetPrefixName2,
      SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.DistrictName      as ShippingDistrict,
      SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.CityName          as ShippingCity,
      SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.Country           as ShippingCountry,
      _Customer.InternationalPhoneNumber                                                        as BillingPhoneNumber,
      cast(0 as abap.dec( 15, 2 ))                                                              as ProductSubTotal,
      _OrderPayments[1: PaymentType = 'AMBER'].Amount                                           as AmberPoints,

      _Shipments,
      _ProductItems,
      _ShippingItems,
      _ProductItemsWithBundle,
      _PaymentInstruments,
      _ReturnItems,
      _Cancellations,
      _Items,
      _CancelledCreditMemos,
      _ReturnCreditMemos,
      _Invoices

}
