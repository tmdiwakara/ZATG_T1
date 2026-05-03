/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_CLOUDPACKING_SHIPPING----------------------------------*
*CDS Description : Shipping details for Cloud Packing App------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Shipping details for Cloud Packing App'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_CLOUDPACKING_SHIPPING
  as select from I_DeliveryDocument as DeliveryDocument
{
  key DeliveryDocument.DeliveryDocument,
      DeliveryDocument._SalesOrganization.AddressBusinessPartnerName1        as PersonName,
      cast('' as abap.char(30))                                              as CompanyName,
      DeliveryDocument._SalesOrganization.AddressPhoneNumber                 as PhoneNumber,
      DeliveryDocument._Partner[1: PartnerFunction='WE'].AddressEmailAddress as Email,
      DeliveryDocument._SalesOrganization.AddressStreetName                  as Street,
      DeliveryDocument._SalesOrganization.AddressStreetPrefixName            as StreetPrefix,
      DeliveryDocument._SalesOrganization.AddressAddStreetPrefixName         as Street2,
      DeliveryDocument._SalesOrganization.AddressPostalCode                  as PostalCode,
      DeliveryDocument._SalesOrganization.AddressDistrict                    as State,
      DeliveryDocument._SalesOrganization.AddressCityName                    as City,
      DeliveryDocument._Partner[1: PartnerFunction='WE'].AddressCountry      as CountryCode
}
