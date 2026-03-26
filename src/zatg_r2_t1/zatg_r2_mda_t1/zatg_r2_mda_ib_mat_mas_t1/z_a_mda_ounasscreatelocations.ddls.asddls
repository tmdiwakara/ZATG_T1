/*&---------------------------------------------------------------------*
*& Abstract Entity Z_A_MDA_OunassCreateLocations                 *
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
@EndUserText.label: 'Ounass Inb: Abstract Location'
define abstract entity Z_A_MDA_OunassCreateLocations
{
  key location_id         : abap.char(4);
      action              : abap.char(10);
      business_partner_id : abap.char(10);
      @Semantics.amount.currencyCode: 'currency_code'
      retail_price        : abap.curr(20,2);
      currency_code       : abap.cuky(5);
      @Semantics.amount.currencyCode: 'currency_code'
      selling_retail      : abap.curr(20,2);
      effective_date      : abap.dats;

      _material           : association to parent Z_A_MDA_OunassMatCreateIn;

}
