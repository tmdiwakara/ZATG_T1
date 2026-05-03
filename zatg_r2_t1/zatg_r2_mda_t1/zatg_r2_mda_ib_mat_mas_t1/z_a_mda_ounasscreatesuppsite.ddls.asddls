/*&---------------------------------------------------------------------*
*& Abstract Entity Z_A_MDA_OunassCreateSuppSite                 *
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
@EndUserText.label: 'Ounass Inb: Abstract Supply Sites'
define abstract entity Z_A_MDA_OunassCreateSuppSite
{
//  key supplier_site_id : abap.int4;
  key business_partner_id  : abap.char(10);
      @Semantics.amount.currencyCode: 'currency_code'
      unit_cost             : abap.curr(20,2);
      currency_code         : abap.cuky(5);

      _material             : association to parent Z_A_MDA_OunassMatCreateIn;
}
