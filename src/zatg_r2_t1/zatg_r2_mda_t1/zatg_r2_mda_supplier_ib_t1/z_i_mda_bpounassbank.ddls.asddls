/*&---------------------------------------------------------------------*
*& Basic View Z_I_MDA_BPOUNASSBANK                                     *
*&---------------------------------------------------------------------*
*& Title        :  Ounass Vendor Portal Inbound Interface S4 HANA
*& Item Ref     :  RICEF MDG_MDA-IB-I0007
*& Date         :  27/05/2025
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
@EndUserText.label: 'Ounass Vendor Portal Bank data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XXL,
    dataClass: #MASTER
}
define view entity Z_I_MDA_BPOunassBank 
as select from I_BusinessPartnerBank as Bnk
association to parent Z_R_MDA_BPOunass as _Vendor on $projection.VendorID = _Vendor.VendorID
{
    key Bnk.BusinessPartner as VendorID,
    key Bnk.BankNumber as BankID,
    key Bnk.BankCountryKey as BankCountryCode,
        Bnk.BankName,
        Bnk.BankAccount,
              
        case when BankCountryKey = 'UK'
             then Bnk.BankNumber 
             else '' 
             end as SORTCode,
             
        case when BankCountryKey = 'US'
             then Bnk.BankNumber
             else ''
             end as ABACode,
        
        case when BankCountryKey = 'IN'
             then Bnk.BankNumber
             else ''
             end as IFSCCode,
             
        Bnk.IBAN as IBANCode,
        
        Bnk.SWIFTCode as SwiftCode,
        Bnk._FactorPayee.BusinessPartner as FactorPayee,
        concat_with_space(
        concat_with_space(Bnk._FactorPayee._BusinessPartner.OrganizationBPName1,
                          Bnk._FactorPayee._BusinessPartner.OrganizationBPName2, 1), 
        concat_with_space(Bnk._FactorPayee._BusinessPartner.OrganizationBPName3,
                          Bnk._FactorPayee._BusinessPartner.OrganizationBPName4, 1),
                      1) as FactorPayeeName,
                      
        _Vendor
}
