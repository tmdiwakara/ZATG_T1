/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_OTC_PARNR_ADDRS_UPD                          *
*CDS Description : Interface view for header partner address *
*                  update                                    *
*------------------------------------------------------------*
*Created/Changed by        |  Date      |Change#/Transport   *
*Rishabh Agarwal (TM6751)  |  20250709  | DS4K902376         *
*Description : Initial Development                           *
*------------------------------------------------------------*/

@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface view for header partner address update'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: {
    serviceQuality: #D,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_I_OTC_PARNR_ADDRS_UPD
  as select from I_SalesDocumentPartner as partner
  association [0..1] to I_PersonAddress            as _PersonAddress        on  $projection.AddressID                    = _PersonAddress.AddressID
                                                                            and $projection.AddressPersonID              = _PersonAddress.AddressPersonID
                                                                            and $projection.AddressObjectType            = '2'
                                                                            and _PersonAddress.AddressRepresentationCode is initial
  association [0..1] to I_AddrOrgNamePostalAddress as _OrgNamePostalAddress on  _OrgNamePostalAddress.AddressID                 = $projection.AddressID
                                                                            and _OrgNamePostalAddress.AddressRepresentationCode is initial
                                                                            and _OrgNamePostalAddress.AddressIsPersonAddress    = 'X'
  association [0..1] to I_OrganizationAddress      as _OrganizationAddress  on  $projection.AddressID                          = _OrganizationAddress.AddressID
                                                                            and $projection.AddressPersonID                    = _OrganizationAddress.AddressPersonID
                                                                            and $projection.AddressObjectType                  = '1'
                                                                            and _OrganizationAddress.AddressRepresentationCode is initial
{

  key SalesDocument,
  key cast( PartnerFunction as abap.char(2) ) as PartnerFunction,
      cast( '' as abap.char(1) )              as CancelFlag,
      cast( '' as abap.char(2) )              as ReasonForRejection,
      AddressPersonID,
      AddressID,
      AddressObjectType,
      Customer,
      FullName,
      EmailAddress,

      /* Associations */
      _PersonAddress,
      _OrgNamePostalAddress,
      _OrganizationAddress


}
