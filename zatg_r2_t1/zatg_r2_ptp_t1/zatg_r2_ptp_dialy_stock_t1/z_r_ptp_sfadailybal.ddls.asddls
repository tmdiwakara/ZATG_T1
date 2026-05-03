/*&--------------------------------------------------------------------------*
*& Interface - Daily Stock on hand integration from Safe Arrival to Al Tayer *
*&---------------------------------------------------------------------------*
*& Title        :  Root view  for SFA Daily Stock                            *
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
@EndUserText.label: 'root view for sfa daily balance'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity z_r_ptp_sfadailybal
  as select from zptp_sfadailybal
   association [1] to I_Product as _Product on $projection.Material = _Product.Product
{
  key   matnr         as Material,
  key   location      as Location,
  key   capture_date  as CaptureDate,
         _Product.BaseUnit as BaseUnit,
        @Semantics.quantity.unitOfMeasure : 'BaseUnit'
        stock_on_hand as StockOnHand,
        @Semantics.quantity.unitOfMeasure : 'BaseUnit'
        in_allocation as InAllocation,
        @Semantics.quantity.unitOfMeasure : 'BaseUnit'
        in_picking    as InPicking,
        @Semantics.quantity.unitOfMeasure : 'BaseUnit'
        non_sellable  as NonSellable,
       
        @Semantics.systemDateTime.createdAt: true
        entered_datetime 
       
}
