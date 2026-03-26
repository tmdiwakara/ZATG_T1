/*&---------------------------------------------------------------------*
*& Abstract Entity z_a_mda_ounasspriceresponse                 *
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
@EndUserText.label: 'Ounass Inb: Abstract Price Response'
define abstract entity z_a_mda_ounasspriceresponse
{
  key location_id      : abap.char(10);
      action           : abap.char(1);
      @Semantics.amount.currencyCode: 'currency_code'
      initial_price    : abap.curr(20,2);
      currency_code    : abap.cuky(5);
      supplier_site_id : abap.int4;
      effective_date   : abap.dats;

//      _ProdDescError   : association to parent Z_A_MDA_OunassMatCreateOut;

}
