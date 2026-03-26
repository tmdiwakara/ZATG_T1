/*&---------------------------------------------------------------------*
*& Abstract entity Z_A_MDA_BPOUNASSCREATECRBANKIN                       *
*&---------------------------------------------------------------------*
*& Title        :  Ounass Vendor Portal Inbound Interface S4 HANA
*& Item Ref     :  RICEF MDG_MDA-IB-I0007
*& Date         :  10/07/2025
*& Author       :  Sharmaan Fakhir / TM6750                            *
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K901749  Initial Development          *
*&---------------------------------------------------------------------*/

@EndUserText.label: 'Ouanss Create CR Bank request structure'
define abstract entity Z_A_MDA_BPOunassCreateCRBankIn

{
  key BankID          : abap.char(15);
  key BankCountryCode : abap.char(3);
      BankName        : abap.char(60);
      BankAccount     : abap.char(18);
      SORTCode        : abap.char(15);
      ABACode         : abap.char(15);
      IBANCode        : abap.char(34);
      IFSCCode        : abap.char(15);
      SwiftCode       : abap.char(11);
      FactorPayeeName : abap.char(163);

     _Vendor    : association to parent Z_A_MDA_BPOunassCreateCRIn;
}
