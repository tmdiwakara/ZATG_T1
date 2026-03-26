@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Ounass PO Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OUNASSPurordITEM 
as select from zotcounassitem
association to parent z_r_otc_ounasspurord as _header on $projection.Reqno = _header.Reqno
{
 
    key zotcounassitem.reqno as Reqno,
    key zotcounassitem.item_mat as ItemMat,
    zotcounassitem.po_num as PoNum,
    @Semantics.quantity.unitOfMeasure: 'uom' 
    zotcounassitem.req_qty as ReqQty,
    zotcounassitem.uom as Uom,
     @Semantics.amount.currencyCode: 'Currency' 
    zotcounassitem.tsf_price as TsfPrice,
    zotcounassitem.currency as Currency,
    zotcounassitem.inc_upcharge as IncUpcharge,
    @Semantics.quantity.unitOfMeasure: 'uom' 
    zotcounassitem.tsf_qty as TsfQty,
    @Semantics.quantity.unitOfMeasure: 'uom' 
    zotcounassitem.deli_qty as DeliQty,
    @Semantics.quantity.unitOfMeasure: 'uom' 
    zotcounassitem.cancel_qty as CancelQty,
    @Semantics.quantity.unitOfMeasure: 'uom' 
    zotcounassitem.ship_qty as ShipQty,
    zotcounassitem.itm_status as ItmStatus,
    zotcounassitem.itm_error as ItmError,
    zotcounassitem.created_by as CreatedBy,
    zotcounassitem.created_at as CreatedAt,
    zotcounassitem.last_changed_by as LastChangedBy,
    zotcounassitem.last_changed_at as LastChangedAt,
    
    
    _header
}
