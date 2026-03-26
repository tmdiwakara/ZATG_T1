/*&---------------------------------------------------------------------*
*& Abstract entity Z_A_MDA_BPOUNASSOUT                                 *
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

@EndUserText.label: 'Ounass Reponse Structure'
define abstract entity Z_A_MDA_BPOunassOut

{
  VendorID      : abap.char(10);
  ReferenceID   : abap.char(20);
  ChangeRequest : abap.numc(12);
  LogStatus     : abap.numc(2);
  LogTypeID     : abap.char(40);
  Log           : abap.string;

}
