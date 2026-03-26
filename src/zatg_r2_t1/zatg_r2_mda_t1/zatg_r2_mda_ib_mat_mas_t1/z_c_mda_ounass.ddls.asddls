/*&---------------------------------------------------------------------*
*& Consumption View Entity Z_C_MDA_OUNASS                 *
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
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Ounass'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_C_MDA_OUNASS
  provider contract transactional_query
  as projection on Z_R_MDA_OUNASS
{
  key product,
      amendment_id,
      s4hana_item, --rms_item,
      brand_code,
      vpn,
      item_desc,
      item_long_desc,
      colour_code,
      size_code,
      ean,
      season_year,
      season_code,
//      season_desc,
      phase_code,
//      phase_desc,
      theme_code,
//      theme_desc,
      industry_code,
//      industry_desc,
      subclass_code,
//      subclass_name,
      merchandise_category_code,

      //    Association
      _attributes : redirected to composition child Z_C_MDA_OUNASS_ATTRIBUTES,
      _locations  : redirected to composition child Z_C_MDA_OUNASS_LOCATIONS,
      _suppsites  : redirected to composition child Z_C_MDA_OUNASS_SUPPSITES,
      _hts        : redirected to composition child Z_C_MDA_OUNASS_HTS

}
