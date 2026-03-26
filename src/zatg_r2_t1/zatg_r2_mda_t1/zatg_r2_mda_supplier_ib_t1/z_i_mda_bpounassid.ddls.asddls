/*&---------------------------------------------------------------------*
*& Basic View Z_I_MDA_BPOUNASSID                                       *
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
@EndUserText.label: 'Ounass Vendor Portal ID data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XL,
    dataClass: #MASTER
}
//Assumption: Only 1 ID Type available for business partner
//ex: Trade License or Passport or any official vendor identification

define view entity Z_I_MDA_BPOunassID 
as select from I_BuPaIdentification as BupId
inner join Z_I_CA_PARAMETER as Param on BupId.BPIdentificationType = Param.PropertyVal1
                                    and Param.RicefID              = 'MDA-IB-I0007'
                                    and Param.ActionCode           = 'VALIDATION_IDNUM'
                                    and Param.PropName1            = 'BP_IDTYPE'
{
    key BupId.BusinessPartner,
        BupId.BPIdentificationType          as IDType,
        BupId.BPIdentificationNumber        as IDNo,
        BupId.ValidityEndDate               as IDExpiryDate
   
} 
