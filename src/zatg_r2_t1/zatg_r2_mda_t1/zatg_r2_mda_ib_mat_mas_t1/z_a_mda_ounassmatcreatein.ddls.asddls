/*&---------------------------------------------------------------------*
*& Abstract Entity Z_A_MDA_OunassMatCreateIn                 *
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
@EndUserText.label: 'Ounass Inb Material: Abstract input'
define root abstract entity Z_A_MDA_OunassMatCreateIn
{
  key product                   : abap.char(40);
      amendment_id              : abap.char(100);
      //      rms_item                  : abap.char(25);
      s4hana_item               : abap.char(25);
      brand_code                : abap.char(10);
      vpn                       : abap.char(30);
      item_desc                 : abap.char(250);
      item_long_desc            : abap.char(1333);
      colour_code               : abap.char(10);
      size_code                 : abap.char(10);
      ean                       : abap.char(25);
      season_year               : abap.char(4);
      season_code               : abap.char(20);
//      season_desc               : abap.char(120);
      phase_code                : abap.char(20);
//      phase_desc                : abap.char(120);
      theme_code                : abap.char(20);
//      theme_desc                : abap.char(120);
      industry_code             : abap.char(20);
//      industry_desc             : abap.char(120);
      subclass_code             : abap.char(20);
//      subclass_name             : abap.char(120);
      merchandise_category_code : abap.char(20);

      attributes                : composition [0..*] of Z_A_MDA_OunassCreateAttributes;
      locations                 : composition [0..*] of Z_A_MDA_OunassCreateLocations;
      suppsite                  : composition [0..*] of Z_A_MDA_OunassCreateSuppSite;
      hts                       : composition [0..*] of Z_A_MDA_OunassCreateHTS;

}
