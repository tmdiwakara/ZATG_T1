/*&---------------------------------------------------------------------*
*& Consumption View Z_C_MDA_BPOUNASSBANK                               *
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

@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Ounass Vendor Portal Bank consumption view'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XXL,
    dataClass: #MASTER
}
define view entity Z_C_MDA_BPOunassBank
as projection on Z_I_MDA_BPOunassBank
{
    key VendorID,
    key BankID,
    key BankCountryCode,
    BankName,
    BankAccount,  
    SORTCode,
    ABACode,
    IBANCode,
    IFSCCode,
    SwiftCode,
    FactorPayee,
    FactorPayeeName,
    
    /* Associations */
    _Vendor: redirected to parent Z_C_MDA_BPOunass 
}
