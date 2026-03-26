/*&--------------------------------------------------------------------------*
*& Interface - Daily Stock on hand integration from Safe Arrival to Al Tayer *
*&---------------------------------------------------------------------------*
*& Title        :  Wrapper for zptp_sfadailybal table                        *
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
@EndUserText.label: 'Wrapper for zptp_sfadailybal'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity z_i_sfa_daily_balance
  as select from zptp_sfadailybal
  association [1] to I_Product as _Product on $projection.Material = _Product.Product
{
  key matnr             as Material,
  key location          as Location,
  key capture_date      as CaptureDate,
      _Product.BaseUnit as UnitField,
      @Semantics.quantity.unitOfMeasure : 'UnitField'
      stock_on_hand     as StockOnHand,
      @Semantics.quantity.unitOfMeasure : 'UnitField'
      in_allocation     as InAllocation,
      @Semantics.quantity.unitOfMeasure : 'UnitField'
      in_picking        as InPicking,
      @Semantics.quantity.unitOfMeasure : 'UnitField'
      non_sellable      as NonSellable,
      
      entered_datetime  as EnteredDatetime,
      iserror           as Iserror,
      error_reason      as ErrorReason

}
