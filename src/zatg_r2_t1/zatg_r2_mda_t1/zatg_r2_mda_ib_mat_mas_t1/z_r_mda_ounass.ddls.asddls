/*&---------------------------------------------------------------------*
*& Root View Entity Z_R_MDA_OUNASS                                 *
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
@EndUserText.label: 'Root view for Ounass'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_MDA_OUNASS
  as select from Z_i_MDA_OUNASS as _product

  composition [0..*] of Z_I_MDA_OUNASS_ATTRIBUTES as _attributes
  composition [0..*] of Z_I_MDA_OUNASS_LOCATIONS  as _locations
  composition [0..*] of Z_I_MDA_OUNASS_SUPPSITES  as _suppsites
  composition [0..*] of Z_I_MDA_OUNASS_HTS        as _hts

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
      _attributes,
      _locations,
      _suppsites,
      _hts
}
