/*&---------------------------------------------------------------------*
*& Abstract Entity Z_A_MDA_OunassCreateHTS                *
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
@EndUserText.label: 'Ounass Inb: Abstract HTS'
define abstract entity Z_A_MDA_OunassCreateHTS
{
  key hts               : abap.char(25);
      hts_desc          : abap.char(120);
      origin_country_id : abap.char(3);
      change_type       : abap.char(20);

      _material         : association to parent Z_A_MDA_OunassMatCreateIn;
}
