/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_CLOUDPACKING_BILLING-----------------------------------*
*CDS Description : Billing details for Cloud Packing App-------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Billing details for Cloud Packing App'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_CLOUDPACKING_BILLING
  as select distinct from I_SalesDocument                as SalesDocument
    inner join            I_SDDocumentMultiLevelProcFlow as SDDocumentMultiLevelProcFlow on  SDDocumentMultiLevelProcFlow.PrecedingDocument          = SalesDocument.SalesDocument
                                                                                         and SDDocumentMultiLevelProcFlow.PrecedingDocumentCategory  = 'C'
                                                                                         and SDDocumentMultiLevelProcFlow.SubsequentDocumentCategory = 'J'
    inner join            I_DeliveryDocument             as DeliveryDocument             on DeliveryDocument.DeliveryDocument = SDDocumentMultiLevelProcFlow.SubsequentDocument

  association [0..1] to Z_I_OTC_CLOUDPACKING_STATENAME as _StateName on _StateName.SDDocument = DeliveryDocument.DeliveryDocument

{

  key SalesDocument.SalesDocument,
  key DeliveryDocument.DeliveryDocument,
      SalesDocument._Partner[1: PartnerFunction='RE'].AddressStreetName             as Address1,
      SalesDocument._Partner[1: PartnerFunction='RE'].AddressStreetPrefix           as Address2,
      SalesDocument._Partner[1: PartnerFunction='RE'].AddressAdditionalStreetPrefix as Address3,
      SalesDocument._Partner[1: PartnerFunction='RE'].AddressCitySearch             as City,
      DeliveryDocument._Partner[1: PartnerFunction='RE'].AddressPOBoxRegion         as StateCode,
      _StateName[1: PartnerFunction='RE'].RegionName                                as StateName,
      SalesDocument._Partner[1: PartnerFunction='RE'].AddressCountry                as CountryCode,
      SalesDocument._Partner[1: PartnerFunction='RE'].AddressCountryDesc            as CountryDesc,
      SalesDocument._Partner[1: PartnerFunction='RE'].AddressPostalCode             as PostalCode,
      SalesDocument._Partner[1: PartnerFunction='RE'].AddressStreetSuffixName       as Latitude,
      SalesDocument._Partner[1: PartnerFunction='RE'].AddressAddStreetSuffixName    as Longitude
}
