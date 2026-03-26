/*&---------------------------------------------------------------------*
*& Base/Interface View Entity Z_I_MDA_OUNASS_LOCATIONS                                 *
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
@EndUserText.label: 'Ounass Inbound: Locaitons'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDA_OUNASS_LOCATIONS
  as select from I_Product as _product

  association to parent Z_R_MDA_OUNASS as _ounass on $projection.product = _ounass.product
{
  key Product                        as product,
  key cast( '' as abap.char(4))      as location_id,
      cast( '' as abap.char(10))     as action,
      cast( 0 as abap.char(10))      as business_partner_id,
      @Semantics.amount.currencyCode: 'currency_code'
      cast( 0.00 as abap.curr(20,2)) as retail_price,
      cast( '' as abap.cuky(5))      as currency_code,
      @Semantics.amount.currencyCode: 'currency_code'
      cast( 0.00 as abap.curr(20,2)) as selling_retail,
      cast( '99991231' as abap.dats) as effective_date,


      //    Association
      _ounass

}
