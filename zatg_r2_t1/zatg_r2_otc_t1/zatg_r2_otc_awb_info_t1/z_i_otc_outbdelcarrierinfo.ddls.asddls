/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_OUTBDELCARRIERINFO          -------------------------*
*CDS Description : Outbound Delivery Carrier Information-----------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Deepthi G (TM6701)   |  20250812     | DS4K902880                     --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Outbound Delivery Carrier Information'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_OUTBDELCARRIERINFO 
  as select distinct from Z_I_DEVELIVERYDOCUMENT_T2 as DeliveryDoc
    left outer join       Z_I_OTC_LATESTDOCUMENTFLOW     as _LatestFlow on _LatestFlow.SubsequentDocument    = DeliveryDoc.DeliveryDocument
    left outer join       I_SDDocumentMultiLevelProcFlow as _vbfa       on  _vbfa.SubsequentDocument         = DeliveryDoc.DeliveryDocument
                                                                        and _vbfa.SubsequentDocumentCategory = _LatestFlow.SubsequentDocumentCategory
                                                                        and _vbfa.ProcessFlowLevel           = _LatestFlow.ProcessFlowLevel
    left outer join       I_SalesDocument                as _vbkd       on _vbfa.PrecedingDocument = _vbkd.SalesDocument
    left outer join       I_SDDocumentMultiLevelProcFlow as _vbfafrddel on  _vbfafrddel.SubsequentDocument        = DeliveryDoc.DeliveryDocument
                                                                        and _vbfafrddel.PrecedingDocumentCategory = 'H'
    left outer join       I_SalesDocument                as _vbkdfrddel on _vbkdfrddel.SalesDocument = _vbfafrddel.PrecedingDocument
//left outer join       I_SalesDocumentItem            as _vbap       on  _vbfa.PrecedingDocument  = _vbap.SalesDocument and _vbap.SalesDocumentItem = '000010'
//left outer join       I_SalesDocumentItem            as _vbapretso on  _vbfafrddel.PrecedingDocument = _vbapretso.SalesDocument and _vbapretso.SalesDocumentItem = '000010'    
    
    association [1..*] to Z_I_CA_PARAMETER               as _param      on  _param.ActionCode  = 'DISPLAY'
                                                                        and _param.RicefID     = 'OTC-OB-I0019'                                                                                                                                                                          
{
    key DeliveryDoc.DeliveryDocument                                                 as DeliveryDocument,
    DeliveryDoc.SDDocumentCategory                                                   as SDDocumentCategory,
    DeliveryDoc.DeliveryDocumentType                                                 as DeliveryDocumentType,
    DeliveryDoc.ZZ1_RAWB_DLH                                                         as ReturnAWBno,
    DeliveryDoc.ZZ1_AWB_DLH                                                          as AWBNumber,                    
    _vbkd.PurchaseOrderByCustomer                                                    as EcomRefNo,
    //_vbkd.PurchaseOrderByShipToParty                                        as CustomerReferenceNumber,  "Commented for FUT_416
    //_vbap.ZZ1_SHIPMENTID_SDI                                                as CustomerReferenceNumber,  "Commented for FUT_489
    ''                                                                        as CustomerReferenceNumber,  //Added for FUT_489
    case DeliveryDoc.SDDocumentCategory         
      when 'J' then
         _param[1: PropName1 = 'FORWARDSHIPMENT'].PropertyVal1                       //'FORWARD'
      when 'T' then
         _param[1: PropName1 = 'REVERSESHIPMENT'].PropertyVal1                       //'REVERSE'
      else ''
      end                                                                            as ShipmentTypeLabel,
    _vbkdfrddel.PurchaseOrderByCustomer                                              as CustomerRefReturnOrder,
    //_vbkdfrddel.PurchaseOrderByShipToParty                                  as CustomerRefRetOrderShipTo  "Commented for FUT_416
    //_vbapretso.ZZ1_SHIPMENTID_SDI                                           as CustomerRefRetOrderShipTo  "Commented for FUT_489
    ''                                                                        as CustomerRefRetOrderShipTo  //Added for FUT_489
}
