/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_RETURN_ORDER                        -----------------*
*CDS Description : Return Orders for Delivery Document       ------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Yasitha Lokunarangoda (TM6875)   |  20250728     | DS4K903113         --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Return Orders for Delivery Document'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_RETURN_ORDER
  as select from I_SalesDocument as ReturnOrder

  association [0..*] to I_SDDocumentMultiLevelProcFlow as _ReturnDelivery on  _ReturnDelivery.PrecedingDocument          = ReturnOrder.SalesDocument
                                                                          and _ReturnDelivery.PrecedingDocumentCategory  = 'H'
                                                                          and _ReturnDelivery.SubsequentDocumentCategory = 'T'

  association [0..*] to I_SDDocumentMultiLevelProcFlow as _Delivery       on  _Delivery.SubsequentDocument         = ReturnOrder.SalesDocument
                                                                          and _Delivery.PrecedingDocumentCategory  = 'J'
                                                                          and _Delivery.SubsequentDocumentCategory = 'H'

  association [0..*] to I_SDDocumentMultiLevelProcFlow as _SalesOrder     on  _SalesOrder.SubsequentDocument         = ReturnOrder.SalesDocument
                                                                          and _SalesOrder.PrecedingDocumentCategory  = 'C'
                                                                          and _SalesOrder.SubsequentDocumentCategory = 'H'
{
  key ReturnOrder.SalesDocument          as ReturnOrder,
      _ReturnDelivery.SubsequentDocument as ReturnDelivery,
      _Delivery.PrecedingDocument        as Delivery,
      _SalesOrder.PrecedingDocument      as SalesOrder
}
where
  ReturnOrder.SDDocumentCategory = 'H'
group by
  ReturnOrder.SalesDocument,
  _ReturnDelivery.SubsequentDocument,
  _Delivery.PrecedingDocument,
  _SalesOrder.PrecedingDocument
