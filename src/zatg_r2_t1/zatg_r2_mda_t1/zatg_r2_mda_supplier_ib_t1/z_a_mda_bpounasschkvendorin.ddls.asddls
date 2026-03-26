/*&---------------------------------------------------------------------*
*& Abstract entity Z_A_MDA_BPOUNASSCHKVENDORIN                          *
*&---------------------------------------------------------------------*
*& Title        :  Ounass Vendor Portal Inbound Interface S4 HANA
*& Item Ref     :  RICEF MDG_MDA-IB-I0007
*& Date         :  30/05/2025
*& Author       :  Sharmaan Fakhir / TM6750                            *
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K901749  Initial Development          *
*&---------------------------------------------------------------------*/

@EndUserText.label: 'Z_A_MDA_BPOunassChkVendorIn'
define abstract entity Z_A_MDA_BPOunassChkVendorIn

  {
     VendorName: abap.char(163);
     BankName: abap.char(60);
     BankAccount: abap.char(18);
     IDNo: abap.char(60);
   
}
