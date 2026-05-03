/*&---------------------------------------------------------------------*
*& Abstract Entity z_a_mda_ounasscreateresponse                 *
*&---------------------------------------------------------------------*
*& Title        :  Material master Inbound Integration from Ounass marketplace
*&                 (Vendor Portal) to S/4HANA
*& Item Ref     :  RICEF MDA-IB-I0016
*& Date         :  29/08/2025
*& Author       :  Shivam Singh / TM7080                               *
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 29/08/2025   Shivam Singh  DS4K903769  Initial Development          *
*&---------------------------------------------------------------------*/
@EndUserText.label: 'Ounass Inb: Abstract Create Response'
define abstract entity z_a_mda_ounasscreateresponse
{
  key error_class       : abap.char(20);
  key error_code        : abap.char(30);
      error_v1          : abap.char(50);
      error_v2          : abap.char(50);
      error_v3          : abap.char(50);
      error_v4          : abap.char(50);
      error_description : abap.string(1000);

      _ProdDescError    : association to parent Z_A_MDA_OunassMatCreateOut;

}
