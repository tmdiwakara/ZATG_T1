/*&---------------------------------------------------------------------*
*& Abstract Entity Z_A_MDA_OunassMatCreateOut                 *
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
@EndUserText.label: 'Ounass Inb: Abstract Output'
define root abstract entity Z_A_MDA_OunassMatCreateOut
{
  key ProductID          : abap.char(40);
      amendment_id       : abap.char(100);
      vpn                : abap.char(30);
      Status             : abap.char(10);
      //      rms_item          : abap.char(25);
      s4hana_item        : abap.char(25);
      size_code          : abap.char(10);
      colour_code        : abap.char(10);
      //      rms_item_parent   : abap.char(25);
      s4hana_item_parent : abap.char(25);

      ProductDescErrors  : composition [0..*] of z_a_mda_ounasscreateresponse;
      //      ProductPriceDef   : composition [0..*] of z_a_mda_ounasspriceresponse;

}
