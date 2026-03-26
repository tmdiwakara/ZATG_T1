/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_ORD_SEARCH_RET_CRMEMOS---------------------------------*
*CDS Description : Return credit memos for order search--------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251217     | DS4K908437       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Return credit memos for order search'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_ORD_SEARCH_RET_CRMEMOS
  as select from I_SalesDocumentItem            as SalesDocumentItem
    inner join   I_SalesDocument                as SalesDocument                on SalesDocumentItem.SalesDocument = SalesDocument.SalesDocument
    inner join   I_SDDocumentMultiLevelProcFlow as SubsequentDocument           on  SalesDocumentItem.SalesDocument               = SubsequentDocument.PrecedingDocument
                                                                                and SalesDocumentItem.SalesDocumentItem           = SubsequentDocument.PrecedingDocumentItem
                                                                                and SalesDocumentItem.SDDocumentCategory          = SubsequentDocument.PrecedingDocumentCategory
                                                                                and SubsequentDocument.SubsequentDocumentCategory = 'H'
    inner join   I_CustomerReturnItem           as CustomerReturnItem           on  SubsequentDocument.SubsequentDocument     = CustomerReturnItem.CustomerReturn
                                                                                and SubsequentDocument.SubsequentDocumentItem = CustomerReturnItem.CustomerReturnItem
    inner join   I_CustomerReturn               as CustomerReturn               on CustomerReturnItem.CustomerReturn = CustomerReturn.CustomerReturn

    left outer join   I_SDDocumentMultiLevelProcFlow as SDDocumentMultiLevelProcFlow on  CustomerReturn.CustomerReturn                           = SDDocumentMultiLevelProcFlow.PrecedingDocument
                                                                                and CustomerReturnItem.CustomerReturnItem                   = SDDocumentMultiLevelProcFlow.PrecedingDocumentItem
                                                                                and SDDocumentMultiLevelProcFlow.PrecedingDocumentCategory  = 'H'
                                                                                and SDDocumentMultiLevelProcFlow.SubsequentDocumentCategory = 'O'
    left outer join   I_BillingDocument              as BillingDocument              on SDDocumentMultiLevelProcFlow.SubsequentDocument = BillingDocument.BillingDocument

  association [0..*] to I_BillingDocumentItem     as _BillingDocumentItems on BillingDocument.BillingDocument = _BillingDocumentItems.BillingDocument
  association        to parent Z_R_OTC_ORD_SEARCH as _OrderHeader          on _OrderHeader.SalesDocument = $projection.SalesDocument
{
  key SalesDocumentItem.SalesDocument,
  key SalesDocumentItem.SalesDocumentItem,
      CustomerReturnItem.CustomerReturn,
      CustomerReturnItem.CustomerReturnItem,
      CustomerReturn.PurchaseOrderByCustomer,
      SalesDocument.PurchaseOrderByCustomer           as SalesDocumentPurchaseOrder,
      SDDocumentMultiLevelProcFlow.SubsequentDocument as CreditMemo,
      BillingDocument.CreationDate,
      BillingDocument.CreationTime,
      _BillingDocumentItems.Product,
      SalesDocumentItem.ZZ1_MATDESCRIPTION_SDI        as ProductDescription,
      _BillingDocumentItems.BillingQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      _BillingDocumentItems.BillingQuantity,
      _BillingDocumentItems.TransactionCurrency,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _BillingDocumentItems.NetAmount,

      _OrderHeader
}
