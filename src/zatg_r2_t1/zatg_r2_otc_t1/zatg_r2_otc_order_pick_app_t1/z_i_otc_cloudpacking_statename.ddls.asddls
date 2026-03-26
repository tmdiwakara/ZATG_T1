/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_CLOUDPACKING_STATENAME-----------------------------------*
*CDS Description : State Name for Cloud Packing App------------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'State Name for Cloud Packing App'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_CLOUDPACKING_STATENAME
  as select from Z_I_REGIONTEXT      as RegionText
    inner join   I_Region            as Region            on  RegionText.Country = Region.Country
                                                          and RegionText.Region  = Region.Region
    inner join   I_SDDocumentPartner as SDDocumentPartner on  Region.Country = SDDocumentPartner.AddressCountry
                                                          and Region.Region  = SDDocumentPartner.AddressPOBoxRegion
{
  key SDDocumentPartner.SDDocument,
  key SDDocumentPartner.PartnerFunction,
  key RegionText.Country,
  key RegionText.Region,
      RegionText.RegionName
}
where
  RegionText.Language = $session.system_language
