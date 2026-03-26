/*&---------------------------------------------------------------------*
*& Abstract entity Z_A_MDA_BPOUNASSATTACHITMIN                          *
*&---------------------------------------------------------------------*
*& Title        :  Ounass Vendor Portal Inbound Interface S4 HANA
*& Item Ref     :  RICEF MDG_MDA-IB-I0007
*& Date         :  08/07/2025
*& Author       :  Sharmaan Fakhir / TM6750                            *
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K901749  Initial Development          *
*&---------------------------------------------------------------------*/

@EndUserText.label: 'Ounass Attachments request structure'
define abstract entity Z_A_MDA_BPOunassAttachItmIn
{
  key DocumentType   : abap.char(6);
  key DocumentNumber : abap.char(60);
      DocumentName   : abap.char(255);
      DocExtension   : abap.char(3);
      Content        : abap.string;
      _Attachment    : association to parent Z_A_MDA_BPOunassAttachIn;

}
