/*-----------------------------------------------------------*
*CDS-View Consumption View for Customer Receipt--------------*
*------------------------------------------------------------*
*CDS Name : Z_C_RTR_CUSTOMER_RECEIPT-------------------------*
*CDS Description : Customer Receipt--------------------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Tharindu Jayawardana (TM6847)  |  20250602  | DS4K901387----*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/

@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RTR-RE-F001 Customer Receipt Consumption'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_RTR_CUSTOMER_RECEIPT
  provider contract transactional_query
  as projection on Z_R_RTR_CUSTOMER_RECEIPT
{
      @UI.lineItem: [ { label: 'Company Code', position: 20, cssDefault: { width: '15%' } } ]
      @UI.selectionField: [{position: 20}]
      @Consumption.valueHelpDefinition: [ { entity: { name: 'I_CompanyCodeStdVH', element: 'CompanyCode' } } ]
      @Consumption.filter: { mandatory: true, selectionType: #SINGLE, multipleSelections: true }
  key CompanyCode,
      @UI.lineItem: [ { label: 'Fiscal Year', position: 30, cssDefault: { width: '15%' } } ]
      @UI.selectionField: [{position: 30} ]
      @Consumption.filter: { mandatory: true, selectionType: #SINGLE, multipleSelections: true }
  key FiscalYear,
      @EndUserText.label: 'Document Number'
      @UI.lineItem: [ { label: 'Document Number', position: 50, cssDefault: { width: '15%' } } ]
      @UI.selectionField: [{position: 50}]
      @Consumption.filter: { selectionType: #RANGE, multipleSelections: true }
  key AccountingDocument,
      @Consumption.filter.hidden: true
      @UI.lineItem: [ { position: 60 } ]
  key AccountingDocumentItem,
      @EndUserText.label: 'Tenant'
      @UI.lineItem: [ { label: 'Tenant', position: 10, cssDefault: { width: '15%' } } ]
      @UI.selectionField: [{ position: 10}]
      @Consumption.valueHelpDefinition: [ { entity: { name: 'I_Customer_VH', element: 'Customer' } } ]
      @Consumption.filter: { mandatory: true, selectionType: #SINGLE, multipleSelections: true }
      Customer,
      @Consumption.filter.hidden: true
      @UI.lineItem: [ { label: 'Tenant Name', position: 11 } ]
      @EndUserText.label: 'Name'
      AddresseeName1,
      @Consumption.filter.hidden: true
      AddressID,
      @Consumption.filter.hidden: true
      PostalCode,
      @Consumption.filter.hidden: true
      StreetName,
      @Consumption.filter.hidden: true
      CityName,
      @Consumption.filter.hidden: true
      CountryShortName,
      @EndUserText.label: 'Lease No'
      @UI.lineItem: [ { label: 'Lease No.', position: 70, cssDefault: { width: '15%' } } ]
      @UI.selectionField: [{position: 60}]
      @Consumption.filter: { selectionType: #RANGE, multipleSelections: true }
      AssetContract,
      @Consumption.filter.hidden: true
      RERentalObject,
      @Consumption.filter.hidden: true
      RERentalObjectName,
      @Consumption.filter.hidden: true
      RealEstateBuilding,
      @Consumption.filter.hidden: true
      REBuildingName,
      @Consumption.filter.hidden: true
      @UI.lineItem: [ { position: 80 } ]
      ContractStartDate,
      @Consumption.filter.hidden: true
      @UI.lineItem: [ { position: 90 } ]
      ContractEndDate,
      @EndUserText.label: 'Receipt Date'
      @UI.lineItem: [ { label: 'Receipt Date', position: 40, cssDefault: { width: '15%' } } ]
      @UI.selectionField: [ {position: 40} ]
      @Consumption.filter: { mandatory: true, selectionType: #SINGLE, multipleSelections: true }
      DocumentDate,
      @Consumption.filter.hidden: true
      DueCalculationBaseDate,
      @Consumption.filter.hidden: true
      @UI.lineItem: [ { position: 70 } ]
      DocumentItemText,
      @Consumption.filter.hidden: true
      @UI.lineItem: [ { position: 70 } ]
      PaymentMethodName,
      @Consumption.filter.hidden: true
      @UI.lineItem: [ { position: 70 } ]
      AssignmentReference,
      @Consumption.filter.hidden: true
      @UI.lineItem: [ { position: 70 } ]
      AccountingDocumentHeaderText,
      @Consumption.filter.hidden: true
      @Semantics: { amount : {currencyCode: 'CompanyCodeCurrency'} }
      AbsoluteAmountInCoCodeCrcy,
      @Consumption.filter.hidden: true
      CompanyCodeCurrency,
      @Consumption.filter.hidden: true
      DocumentReferenceID,
      @Consumption.filter.hidden: true
      SF_Status,      
      @EndUserText.label: 'SalesForce Message'
      @Consumption.filter.hidden: true
      SF_Message,
      @Consumption.filter.hidden: true
      PaymentMethod
}
