/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_ORD_SEARCH_RET_ITEMS-----------------------------------*
*CDS Description : Return items for order search---------------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251217     | DS4K908437       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Return items for order search'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_ORD_SEARCH_RET_ITEMS
  as select from    I_SalesDocumentItem            as SalesDocumentItem
    inner join      I_SDDocumentMultiLevelProcFlow as SubsequentDocument           on  SalesDocumentItem.SalesDocument               = SubsequentDocument.PrecedingDocument
                                                                                   and SalesDocumentItem.SalesDocumentItem           = SubsequentDocument.PrecedingDocumentItem
                                                                                   and SalesDocumentItem.SDDocumentCategory          = SubsequentDocument.PrecedingDocumentCategory
                                                                                   and SubsequentDocument.SubsequentDocumentCategory = 'H'
    inner join      I_CustomerReturnItem           as CustomerReturnItem           on  SubsequentDocument.SubsequentDocument     = CustomerReturnItem.CustomerReturn
                                                                                   and SubsequentDocument.SubsequentDocumentItem = CustomerReturnItem.CustomerReturnItem
    inner join      I_CustomerReturn               as CustomerReturn               on CustomerReturnItem.CustomerReturn = CustomerReturn.CustomerReturn

    left outer join I_SDDocumentMultiLevelProcFlow as SDDocumentMultiLevelProcFlow on  CustomerReturn.CustomerReturn                           = SDDocumentMultiLevelProcFlow.PrecedingDocument
                                                                                   and CustomerReturnItem.CustomerReturnItem                   = SDDocumentMultiLevelProcFlow.PrecedingDocumentItem
                                                                                   and SDDocumentMultiLevelProcFlow.PrecedingDocumentCategory  = 'H'
                                                                                   and SDDocumentMultiLevelProcFlow.SubsequentDocumentCategory = 'K'
    left outer join I_BillingDocument              as BillingDocument              on SDDocumentMultiLevelProcFlow.SubsequentDocument = BillingDocument.BillingDocument
{
  key SalesDocumentItem.SalesDocument,
  key SalesDocumentItem.SalesDocumentItem,
      CustomerReturnItem.CustomerReturn,
      CustomerReturnItem.CustomerReturnItem,
      CustomerReturn.PurchaseOrderByCustomer,
      CustomerReturn.GoodsMovementStatus,
      CustomerReturn._SDDocumentReason.SDDocumentReason                              as ReasonCode,
      CustomerReturn._SDDocumentReason._Text[1: Language = $session.system_language] as ReasonText,
      CustomerReturn.CreationDate,
      CustomerReturn.CreationTime,
      CustomerReturn.LastChangeDate,
      CustomerReturn.LastChangeDateTime                                              as LastChangeTime,
      CustomerReturnItem.Material                                                    as ProductID,
      CustomerReturnItem.ZZ1_SHIPMENTID_SDI                                          as ShipmentID,
      SalesDocumentItem.Material                                                     as OrderProductID,
      SalesDocumentItem.ZZ1_MATDESCRIPTION_SDI                                       as OrderProductDescription,
      CustomerReturnItem.OrderQuantityUnit                                           as ItemQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'ItemQuantityUnit'
      CustomerReturnItem.OrderQuantity                                               as ItemQuantity,
      case when SDDocumentMultiLevelProcFlow.SubsequentDocument is not null then 'APPROVED'
           else 'NOT APPROVED' end                                                   as ApprovalStatus,
      case when BillingDocument.BillingDocumentIsCancelled = 'C' then 'REFUNDED'
      else 'NOT REFUNDED' end                                                        as RefundStatus,
      CustomerReturnItem._ReturnReason._Text[1: Language = $session.system_language].ReturnReasonName
}
