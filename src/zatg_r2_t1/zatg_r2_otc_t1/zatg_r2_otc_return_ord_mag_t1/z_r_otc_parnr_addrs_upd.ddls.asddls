/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_R_OTC_PARNR_ADDRS_UPD                          *
*CDS Description : Root view for header partner address      *
*                  update                                    *
*------------------------------------------------------------*
*Created/Changed by        |  Date      |Change#/Transport   *
*Rishabh Agarwal (TM6751)  |  20250709  | DS4K902376         *
*Description : Initial Development                           *
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for Header partner address update'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: {
    serviceQuality: #D,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_PARNR_ADDRS_UPD
  as select from Z_I_OTC_PARNR_ADDRS_UPD as partner
{

  key SalesDocument,
  key PartnerFunction,
      CancelFlag,
      ReasonForRejection,
//      AddressPersonID,
//      AddressID,
//      AddressObjectType,
      Customer,
      EmailAddress,
      /* Associations */
      _PersonAddress.CityName                as CityName,
      _PersonAddress.Country                 as Country,
      _PersonAddress.DistrictName            as DistrictName,
      _PersonAddress.Region                  as Region,
      _PersonAddress.StreetName              as StreetName,
      _PersonAddress.StreetPrefixName1       as StreetPrefixName1,
      _PersonAddress.StreetPrefixName2       as StreetPrefixName2,
      _PersonAddress.StreetSuffixName1       as StreetSuffixName1,
      _PersonAddress.StreetSuffixName2       as StreetSuffixName2,
      _PersonAddress.PostalCode              as PostalCode,
      _OrganizationAddress.AddresseeFullName as AddresseeFullName,
      _OrganizationAddress.AddresseeName1    as OrganizationName1,
      _OrganizationAddress.AddresseeName2    as OrganizationName2,
      _OrganizationAddress.AddresseeName3    as OrganizationName3,
      _OrganizationAddress.AddresseeName4    as OrganizationName4,
      cast('' as abap.char(30) )             as PhoneNumber
}
