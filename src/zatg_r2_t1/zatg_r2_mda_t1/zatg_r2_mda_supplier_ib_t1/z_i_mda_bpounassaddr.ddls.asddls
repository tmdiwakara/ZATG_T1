/*&---------------------------------------------------------------------*
*& Basic View Z_I_MDA_BPOUNASSADDR                                     *
*&---------------------------------------------------------------------*
*& Title        :  Ounass Vendor Portal Inbound Interface S4 HANA
*& Item Ref     :  RICEF MDG_MDA-IB-I0007
*& Date         :  28/05/2025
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
@EndUserText.label: 'Ounass BP Address Data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XXL,
    dataClass: #MASTER
}
define view entity Z_I_MDA_BPOunassAddr 
as select from Z_I_BusinessPartnerAddress_2 as Addr 
left outer join I_AddressEmailAddress_2 as Email on Addr.AddressNumber = Email.AddressID
                                                and Email.EmailAddressIsCurrentDefault = 'X'
left outer join I_AddressPhoneNumber_2  as Phone on Addr.AddressNumber = Phone.AddressID
                                                and Phone.PhNmbrIsCurrentOverallDefault = 'X'
left outer join I_AddressFaxNumber_2    as Fax   on Addr.AddressNumber = Fax.AddressID
                                                and Fax.FaxNumberIsCurrentDefault = 'X'

{
    key Addr.BusinessPartner,
        concat_with_space(
        concat_with_space(
        concat_with_space(Addr.StreetName,
                          Addr.StreetPrefixName, 1),
        concat_with_space(Addr.AdditionalStreetPrefixName,
                          Addr.StreetSuffixName, 1),
                          1), Addr.AdditionalStreetSuffixName, 1) as Address, 
        Addr.Country,
        Addr.CityName as City,
        Addr.Region as State,
        Addr.PostalCode,
        Email.EmailAddress as Email,
        Phone.PhoneAreaCodeSubscriberNumber as Phone,
        Fax.FaxAreaCodeSubscriberNumber as Fax

}
      
