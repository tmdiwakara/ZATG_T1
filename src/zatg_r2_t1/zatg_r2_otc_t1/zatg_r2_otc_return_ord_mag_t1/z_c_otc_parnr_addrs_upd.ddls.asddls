/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_C_OTC_PARNR_ADDRS_UPD                          *
*CDS Description : Consumption view for header partner       *
*                  address update                            *
*------------------------------------------------------------*
*Created/Changed by        |  Date      |Change#/Transport   *
*Rishabh Agarwal (TM6751)  |  20250709  | DS4K902376         *
*Description : Initial Development                           *
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for partner function address update'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType: {
    serviceQuality: #D,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_PARNR_ADDRS_UPD
  provider contract transactional_query
  as projection on Z_R_OTC_PARNR_ADDRS_UPD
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
      CityName,
      Country,
      DistrictName,
      Region,
      StreetName,
      StreetPrefixName1,
      StreetPrefixName2,
      StreetSuffixName1,
      StreetSuffixName2,
      PostalCode,
      AddresseeFullName,
      OrganizationName1,
      OrganizationName2,
      OrganizationName3,
      OrganizationName4,
      PhoneNumber
}
