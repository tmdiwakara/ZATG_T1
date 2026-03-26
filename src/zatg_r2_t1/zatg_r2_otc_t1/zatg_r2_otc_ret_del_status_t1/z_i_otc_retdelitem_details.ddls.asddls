/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_RETDELITEM_DETAILS          -------------------------*
*CDS Description : Return Delivery Item Details   -----------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Deepthi G (TM6701)   |  20250716     | DS4K903109                     --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Return Delivery Item Details'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_RETDELITEM_DETAILS 
  as select from I_DeliveryDocumentItem
  association [1..*] to I_SDDocumentMultiLevelProcFlow as _vbfa   on   $projection.DeliveryDocument     = _vbfa.SubsequentDocument
                                                                  and  $projection.DeliveryDocumentItem = _vbfa.SubsequentDocumentItem
                                                                  and _vbfa.PrecedingDocumentCategory   = 'J'
  association [1..*] to Z_I_OTC_HSCODE_QUANUOM         as _hscode on   $projection.DeliveryDocument = _hscode.DeliveryDocument
                                                                  and  $projection.DeliveryDocumentItem = _hscode.DeliveryDocumentItem                                                               
  association [1..*] to Z_I_CA_PARAMETER               as _param  on  _param.ActionCode  = 'DISPLAY'
                                                                  and _param.RicefID     = 'OTC-OB-I0022'
{
    key DeliveryDocument,           
    key DeliveryDocumentItem,       
    _vbfa.PrecedingDocument        as ForwardDeliveryDoc,
    _vbfa.PrecedingDocumentItem    as ForwardDeliveryItem,
    Material                       as SKUProductCode,
    @Semantics.quantity.unitOfMeasure: 'BaseUnit'
    ActualDeliveredQtyInBaseUnit   as ReceviedQuantity,
    BaseUnit                       as BaseUnit,
    _hscode.DeliveryQuantityUnit   as QuantityUOM,
    _hscode.CustomHSCode           as CustomHSCode,
    _param[1: PropName1 = 'ISEXTRA'].PropertyVal1           as  IsExtra,
    _param[1: PropName1 = 'GOODSCONDITION'].PropertyVal1    as  GoodsCondition
}
