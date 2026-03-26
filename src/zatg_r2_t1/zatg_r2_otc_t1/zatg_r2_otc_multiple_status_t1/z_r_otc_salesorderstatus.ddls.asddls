/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_R_OTC_SALESORDERSTATUS-------------------------------------*
*CDS Description : Root View for Sales Order Status-----------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Yasitha Lokunarangoda (TM6875)     |  20250827     | DS4K904091       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for Sales Order Status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_SALESORDERSTATUS
  as select distinct from I_SalesDocument                as SalesDocument
    inner join            I_SalesDocumentItem            as SalesDocumentItem on SalesDocument.SalesDocument = SalesDocumentItem.SalesDocument
    left outer join       I_SDDocumentMultiLevelProcFlow as SDProcFlow        on  SalesDocumentItem.SalesDocument            = SDProcFlow.PrecedingDocument
                                                                              and SalesDocumentItem.SalesDocumentItem        = SDProcFlow.PrecedingDocumentItem
                                                                              and (
                                                                                 (
                                                                                   SDProcFlow.PrecedingDocumentCategory      = 'C'
                                                                                   and SDProcFlow.SubsequentDocumentCategory = 'J'
                                                                                 )
                                                                                 or(
                                                                                   SDProcFlow.PrecedingDocumentCategory      = 'H'
                                                                                   and SDProcFlow.SubsequentDocumentCategory = 'T'
                                                                                 )
                                                                               )
    left outer join       I_DeliveryDocument             as DeliveryDocument  on SDProcFlow.SubsequentDocument = DeliveryDocument.DeliveryDocument
    left outer join       I_SalesDocumentPartner         as ReturnCarrier     on  DeliveryDocument.DeliveryDocument = ReturnCarrier.SalesDocument
                                                                              and ReturnCarrier.PartnerFunction     = 'ZR'
    left outer join       I_SDDocumentMultiLevelProcFlow as ForwardProcFlow   on  SalesDocument.SalesDocument               = ForwardProcFlow.SubsequentDocument
                                                                              and ForwardProcFlow.PrecedingDocumentCategory = 'C'
    left outer join       I_SalesDocument                as ForwardOrder      on ForwardProcFlow.PrecedingDocument = ForwardOrder.SalesDocument

  association [0..1] to z_i_otc_del_pickup_attempts as _PickupAttempts  on DeliveryDocument.DeliveryDocument = _PickupAttempts.Deliveryno
  association [0..1] to I_BusinessPartner           as _ReturnCarrierBP on ReturnCarrier.Customer = _ReturnCarrierBP.BusinessPartner

{
  key    SalesDocument.SalesDocument          as SDDocument,
  key    SalesDocumentItem.SalesDocumentItem  as SDDocumentItem,
         SalesDocument.SDDocumentCategory,
         SalesDocument.SalesDocumentType      as SDDocumentType,
         case
         when SalesDocument.SDDocumentCategory = 'C'
         then SalesDocument.PurchaseOrderByCustomer
         when SalesDocument.SDDocumentCategory = 'H'
         then ForwardOrder.PurchaseOrderByCustomer
         else ''
         end                                  as EcomOrder,
         case
         when SalesDocument.SDDocumentCategory = 'H'
         then SalesDocument.PurchaseOrderByCustomer
         else ''
         end                                  as ReturnEcomOrder,
         SalesDocumentItem.ZZ1_SHIPMENTID_SDI as ShipmentID,
         cast('' as abap.char(50))            as StatusCode,
         DeliveryDocument.DeliveryDocument,
         case
         when DeliveryDocument.SDDocumentCategory = 'J' then DeliveryDocument.ZZ1_AWB_DLH
         when DeliveryDocument.SDDocumentCategory = 'T' then DeliveryDocument.ZZ1_RAWB_DLH
         else ''
         end                                  as TrackingNumber,
         _PickupAttempts.AttemptCount         as PickupAttempts,
         case
         when DeliveryDocument.SDDocumentCategory = 'T' then _ReturnCarrierBP.SearchTerm2
         else ''
         end                                  as ReturnCarrier,
         SalesDocumentItem.SDDocumentRejectionStatus,
         cast('' as abap.char(30) )           as EventType,
         cast('' as abap.char(30))            as BoundaryApp
}
