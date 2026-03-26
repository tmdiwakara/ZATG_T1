/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_RETDEL_GATEPASS             -------------------------*
*CDS Description : Return Delivery Gate Pass      -----------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Deepthi G (TM6701)   |  20250716     | DS4K903109                     --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Return Delivery Gate Pass'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_RETDEL_GATEPASS 
  as select from I_DeliveryDocument
  association [1..*] to Z_I_CA_PARAMETER         as _param    on  _param.ActionCode  = 'DISPLAY'
                                                              and _param.RicefID     = 'OTC-OB-I0022'
{
    key DeliveryDocument,
        _param[1: PropName1 = 'GATEPASSNO'].PropertyVal1            as  gatePassNumber,
        _param[1: PropName1 = 'GATEPASSDIR'].PropertyVal1           as  gatePassDirection,
        ActualGoodsMovementDate,
        ActualGoodsMovementDate as dateOfReceivingBackGoods       
}
