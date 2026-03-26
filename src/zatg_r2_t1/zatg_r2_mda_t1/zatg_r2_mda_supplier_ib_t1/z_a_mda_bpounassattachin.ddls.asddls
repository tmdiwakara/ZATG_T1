/*&---------------------------------------------------------------------*
*& Abstract entity Z_A_MDA_BPOUNASSATTACHIN                             *
*&---------------------------------------------------------------------*
*& Title        :  Ounass Vendor Portal Inbound Interface S4 HANA
*& Item Ref     :  RICEF MDG_MDA-IB-I0007
*& Date         :  07/07/2025
*& Author       :  Sharmaan Fakhir / TM6750                            *
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K901749  Initial Development          *
*&---------------------------------------------------------------------*/

@EndUserText.label: 'Ounass Attachments request structure'
define root abstract entity Z_A_MDA_BPOunassAttachIn
{
  key ChangeRequest  : abap.numc(12);
      Itm            : composition [0..*] of Z_A_MDA_BPOunassAttachItmIn;
}
