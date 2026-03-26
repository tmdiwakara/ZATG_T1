/*&---------------------------------------------------------------------*
*& Basic View Z_I_MDA_BPOUNASSCONTACT                                   *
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
@EndUserText.label: 'Ounass Vendor Portal Contact Person'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #L,
    dataClass: #MASTER
}
define view entity Z_I_MDA_BPOunassContact 
as select from I_BPContactToFuncAndDept as Contct

{
    key Contct.BusinessPartnerCompany as BusinesPartner,
        Contct.BusinessPartnerPerson,
        concat_with_space( Contct._BusinessPartnerPerson.FirstName, 
                           Contct._BusinessPartnerPerson.LastName, 1 ) as ContactPersonName
        
} where Contct.ContactPersonDepartment = 'Z001'
