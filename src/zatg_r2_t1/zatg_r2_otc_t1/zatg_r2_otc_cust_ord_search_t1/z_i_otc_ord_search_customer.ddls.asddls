/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_ORD_SEARCH_CUSTOMER------------------------------------*
*CDS Description : Customer details for order search-----------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251217     | DS4K908437       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer details for order search'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_ORD_SEARCH_CUSTOMER
  as select from I_SalesDocument        as SalesDocument
    inner join   I_SalesDocumentPartner as Customer on  SalesDocument.SalesDocument = Customer.SalesDocument
                                                    and Customer.PartnerFunction    = 'AG'

  association [0..1] to I_AddressEmailAddress_2 as _CustomerEmail       on  Customer.AddressID          = _CustomerEmail.AddressID
                                                                        and _CustomerEmail.EmailAddress is not initial
  association [0..1] to I_AddressPhoneNumber    as _CustomerPhoneNumber on  _CustomerPhoneNumber.AddressID                = Customer.AddressID
                                                                        and _CustomerPhoneNumber.InternationalPhoneNumber is not initial
{
  key SalesDocument.SalesDocument,
      SalesDocument.SoldToParty                          as Customer,
      max(_CustomerEmail.EmailAddress)                   as EmailAddress,
      max(_CustomerPhoneNumber.InternationalPhoneNumber) as InternationalPhoneNumber
}
group by
  SalesDocument.SalesDocument,
  SalesDocument.SoldToParty
