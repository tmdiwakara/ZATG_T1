/*&--------------------------------------------------------------------------*
*& Interface - Daily Stock on hand integration from Safe Arrival to Al Tayer *
*&---------------------------------------------------------------------------*
*& Title        :  Consumption view  for SFA Daily Stock                     *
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
@EndUserText.label: 'consumption view for sfa daily balance'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity z_c_ptp_sfadailybal
  provider contract transactional_query
  as projection on z_r_ptp_sfadailybal
{
  key   Material,
  key   Location,
  key  CaptureDate,
        BaseUnit,
        @Semantics.quantity.unitOfMeasure : 'BaseUnit'
        StockOnHand,
        @Semantics.quantity.unitOfMeasure : 'BaseUnit'
        InAllocation,
        @Semantics.quantity.unitOfMeasure : 'BaseUnit'
        InPicking,
        @Semantics.quantity.unitOfMeasure : 'BaseUnit'
        NonSellable
       
     
}
