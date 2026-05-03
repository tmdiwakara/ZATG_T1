@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FareyE Sunspended Qty calculation'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_SUSPENDED_QTY as select distinct from I_SDDocumentMultiLevelProcFlow as _vbfa
inner join I_SalesDocumentItem as vbap
on _vbfa.PrecedingDocument = vbap.SalesDocument 
left outer join Z_I_OTC_ECOMCANCEL as EcomCancel
on _vbfa.SubsequentDocument = EcomCancel.OutboundDeliveryNumber
and _vbfa.PrecedingDocument = EcomCancel.SalesOrder

{
_vbfa.SubsequentDocument as Delivery,
_vbfa.PrecedingDocument as salesorder,

cast( sum( vbap.OrderQuantity ) as abap.dec(15,3) ) as SOQty,
    cast( sum( EcomCancel.OrderQuantity ) as abap.dec(15,3) ) as CancelQty,

    cast( sum( vbap.OrderQuantity ) as abap.dec(15,3) )
      - cast( sum( EcomCancel.OrderQuantity ) as abap.dec(15,3) ) as NonSuspendedQty

     
} group by _vbfa.SubsequentDocument ,_vbfa.PrecedingDocument
