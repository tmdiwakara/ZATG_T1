/*&---------------------------------------------------------------------*
*& Consumption View Entity Z_C_MDA_OUNASS_ATTRIBUTES                 *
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
@EndUserText.label: 'Ounass Inb: Attributes Projection view'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_C_MDA_OUNASS_ATTRIBUTES
  as projection on Z_I_MDA_OUNASS_ATTRIBUTES
{
  key product,
  key uda_id,
      uda_value,
      uda_text,
      change_type,

      /* Associations */
      _ounass : redirected to parent Z_C_MDA_OUNASS
}
