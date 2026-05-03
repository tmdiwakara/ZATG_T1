/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_CLOUDPACKING_DELIVERY----------------------------------*
*CDS Description : Delivery details for Cloud Packing App------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Delivery details for Cloud Packing App'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_CLOUDPACKING_DELIVERY
  as select from I_DeliveryDocument as DeliveryDocument

  association [0..1] to Z_I_REGIONTEXT                 as _RegionText on  _RegionText.Country  = $projection.CountryCode
                                                                      and _RegionText.Region   = $projection.StateCode
                                                                      and _RegionText.Language = $session.system_language
  association [0..1] to Z_I_OTC_CLOUDPACKING_STATENAME as _StateName  on  _StateName.SDDocument = DeliveryDocument.DeliveryDocument
{

  key DeliveryDocument.DeliveryDocument,
      DeliveryDocument._Partner[1: PartnerFunction='WE'].AddressStreetName             as Address1,
      DeliveryDocument._Partner[1: PartnerFunction='WE'].AddressStreetPrefix           as Address2,
      DeliveryDocument._Partner[1: PartnerFunction='WE'].AddressAdditionalStreetPrefix as Address3,
      DeliveryDocument._Partner[1: PartnerFunction='WE'].AddressCitySearch             as City,
      DeliveryDocument._Partner[1: PartnerFunction='WE'].AddressPOBoxRegion            as StateCode,
      _StateName[1: PartnerFunction='WE'].RegionName                                   as StateName,
      DeliveryDocument._Partner[1: PartnerFunction='WE'].AddressCountry                as CountryCode,
      DeliveryDocument._Partner[1: PartnerFunction='WE'].AddressCountryDesc            as CountryDesc,
      DeliveryDocument._Partner[1: PartnerFunction='WE'].AddressPostalCode             as PostalCode,
      DeliveryDocument._Partner[1: PartnerFunction='WE'].AddressStreetSuffixName       as Latitude,
      DeliveryDocument._Partner[1: PartnerFunction='WE'].AddressAddStreetSuffixName    as Longitude
}
