/*&---------------------------------------------------------------------*
*& Consumption View Z_C_MDA_BPOUNASS                                    *
*&---------------------------------------------------------------------*
*& Title        :  Ounass Vendor Portal Inbound Interface S4 HANA
*& Item Ref     :  RICEF MDG_MDA-IB-I0007
*& Date         :  30/05/2025
*& Author       :  Sharmaan Fakhir / TM6750                            *
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K901749  Initial Development          *
*&---------------------------------------------------------------------*/

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Ounass Vendor Portal consumption view'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XL,
    dataClass: #MASTER
}
define root view entity Z_C_MDA_BPOunass 
provider contract transactional_query 
as projection on Z_R_MDA_BPOunass
{
    key VendorID,
    VendorName,
    ReferenceID,
    ContactPersonName,
    Email,
    Phone,
    Fax,
    Address,
    Country,
    City,
    State,
    PostalCode,
    IDType,
    IDNo,
    IDExpiryDate,
    TaxCategory,
    TaxNo,
    DZitNo,
    ShipmentTerms,
    PaymentTerms,
    IsEFTVendor,
    InvoiceCurrencyCode,
    
    RequestType,

    /* Associations */
    _Bank: redirected to composition child Z_C_MDA_BPOunassBank
}
