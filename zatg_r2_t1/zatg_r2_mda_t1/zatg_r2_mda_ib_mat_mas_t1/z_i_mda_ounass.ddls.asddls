/*&---------------------------------------------------------------------*
*& Base/Interface View Entity Z_I_MDA_OUNASS                  *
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
@EndUserText.label: 'Basic view for Ounass'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDA_OUNASS
  as select from I_Product as _product
{
  key Product                     as product,
      cast( '' as abap.char(100)) as amendment_id,
      cast( '' as abap.char(25))  as s4hana_item, --rms_item,
      cast( '' as abap.char(10))  as brand_code,
      cast( '' as abap.char(30))  as vpn,
      cast( '' as abap.char(250)) as item_desc,
      cast( '' as abap.char(1333)) as item_long_desc,
      cast( '' as abap.char(10))  as colour_code,
      cast( '' as abap.char(10))  as size_code,
      cast( '' as abap.char(25))  as ean,
      cast( ''  as abap.char(4)) as season_year,
      cast( ''  as abap.char(20)) as season_code,
//      cast( '' as abap.char(120)) as season_desc,
      cast( ''  as abap.char(20)) as phase_code,
//      cast( '' as abap.char(120)) as phase_desc,
      cast( ''  as abap.char(20)) as theme_code,
//      cast( '' as abap.char(120)) as theme_desc,
      cast( ''  as abap.char(20)) as industry_code,
//      cast( '' as abap.char(120)) as industry_desc,
      cast( ''  as abap.char(20)) as subclass_code,
//      cast( '' as abap.char(120)) as subclass_name,
      cast( ''  as abap.char(20))      as merchandise_category_code

}
