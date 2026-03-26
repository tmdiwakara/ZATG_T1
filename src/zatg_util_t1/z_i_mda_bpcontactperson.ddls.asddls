/*&---------------------------------------------------------------------*
*& Basic View Z_I_MDA_BPContactPerson                                          *
*&---------------------------------------------------------------------*
*& Title        :  Ariba Supplier Interface
*& Item Ref     :  RICEF MDG_ARB-OB-I0001
*& Date         :  15/09/2025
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
@EndUserText.label: 'Business Partner Contact Person'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #L,
    dataClass: #MASTER
}
define view entity Z_I_MDA_BPContactPerson
as select from      I_BusinessPartner        as header
    left outer join Z_I_BPRelationship_2     as relation on header.BusinessPartner = relation.BusinessPartner2 
                                                        and relation.RelationshipCategory  = 'BUR001'
    left outer join I_BPContactToFuncAndDept as Dept     on relation.BusinessPartner1 = Dept.BusinessPartnerCompany
                                                        and relation.BusinessPartner2 = Dept.BusinessPartnerPerson

{

  key relation.BusinessPartner1                                as BusinessPartner,
  key case when relation.BusinessPartner2 is not initial
           then relation.BusinessPartner2
           else header.BusinessPartner end                     as ContactPerson,
  key relation.ValidityEndDate                                 as ValidityEndDate,
      relation.ValidityStartDate                               as ValidityStartDate,
      header.BusinessPartnerUUID                               as ContactPersonUUID,
      concat_with_space(header.LastName, header.FirstName, 1 ) as ContactPersonFullName,
      Dept.EmailAddress                                        as EmailAddress,
      Dept.PhoneNumber                                         as PhoneNumber,
      Dept.ContactPersonDepartment                             as ContactPersonDepartment              

}
where header.BusinessPartnerCategory = '1'
  and header.BusinessPartnerGrouping = 'Z005'
