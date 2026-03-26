/*&---------------------------------------------------------------------*
*& Base/Interface View Entity Z_I_MDA_OUNASS_SUPPSITES                                 *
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
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Ounass Inbound: Supplier Sites'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDA_OUNASS_SUPPSITES
  as select from I_Product as _product

  association to parent Z_R_MDA_OUNASS as _ounass on $projection.product = _ounass.product
{
  key Product                     as product,
  //key cast( 0 as abap.int4)       as supplier_site_id,
//  key cast( 0 as abap.int4)       as business_partner_id,
key cast( 0 as abap.char(10))      as business_partner_id,
      @Semantics.amount.currencyCode: 'currency_code'
      cast( 0 as abap.curr(20,2)) as unit_cost,
      cast( '' as abap.cuky(5))   as currency_code,

      //    Association
      _ounass

}
