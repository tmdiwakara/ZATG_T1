/*-----------------------------------------------------------*
*CDS-View Root View for Customer Receipt---------------------*
*------------------------------------------------------------*
*CDS Name : Z_R_RTR_CUSTOMER_RECEIPT-------------------------*
*CDS Description : Customer Receipt--------------------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Tharindu Jayawardana (TM6847)  |  20250602  | DS4K901387----*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/

@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RTR-RE-F001 Customer Receipt Root View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_RTR_CUSTOMER_RECEIPT
  as select distinct from Z_I_RTR_Customer_Receipt
{
  key CompanyCode,
  key FiscalYear,
  key AccountingDocument,
  key AccountingDocumentItem,
  Customer,
  AddresseeName1,
  AddressID,
  PostalCode,
  StreetName,
  CityName,
  CountryShortName,
  AssetContract,
  RERentalObject,
  RERentalObjectName,
  RealEstateBuilding,
  REBuildingName,
  ContractStartDate,
  ContractEndDate,
  DocumentDate,
  DueCalculationBaseDate,
  DocumentItemText,
  PaymentMethodName,
  AssignmentReference,
  AccountingDocumentHeaderText,
  @Semantics: { amount : {currencyCode: 'CompanyCodeCurrency'} }
  AbsoluteAmountInCoCodeCrcy,
  CompanyCodeCurrency,
  DocumentReferenceID,
  PaymentMethod,
  SF_Status,
  SF_Message
}
