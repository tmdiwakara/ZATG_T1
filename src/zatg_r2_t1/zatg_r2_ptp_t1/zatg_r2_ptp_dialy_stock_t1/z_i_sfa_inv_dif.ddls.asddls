/*&--------------------------------------------------------------------------*
*& Interface - Daily Stock on hand integration from Safe Arrival to Al Tayer *
*&---------------------------------------------------------------------------*
*& Title        :  Wrapper for zptp_sfa_inv_dif table                        *
*& Item Ref     :  PTP-IB-I0008                                              *
*& Date         :  24/07/2025                                                *
*& Author       :  Madhavi Kuruppu/TM6383                                    *
*&---------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                           *
*&---------------------------------------------------------------------------*
*& Date         Programmer         Request #            Description          *
*&---------------------------------------------------------------------------*
*&24/07/2025    Madhavi Kuruppu    DS4K902567     Initial Development        *
*&---------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Wrapper for zptp_sfa_inv_dif'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity z_i_sfa_inv_dif
  as select from zptp_sfa_inv_dif
  association [1] to I_Product as _Product on $projection.Material = _Product.Product
{
  key matnr             as Material,
  key location          as Location,
      _Product.BaseUnit as UnitField,
      @Semantics.quantity.unitOfMeasure : 'UnitField'
      sap_avl_stk       as SapAvailableStock,
      @Semantics.quantity.unitOfMeasure : 'UnitField'
      sap_trb_stk       as SapTroubleStock,
      @Semantics.quantity.unitOfMeasure : 'UnitField'
      sfa_avl_stk       as SfaAvailableStock,
      @Semantics.quantity.unitOfMeasure : 'UnitField'
      sfa_trb_stk       as SfaTroubleStock,
      capture_date      as CaptureDate,
      comments          as Comments,
      entered_datetime  as EnteredDatetime
}
