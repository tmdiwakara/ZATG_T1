@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage Incident Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #MIXED
@ObjectModel.usageType.sizeCategory: #L

define view entity Z_I_PTP_DAMAGEINCIDENTITEM
  as select from zptp_inc_item
  association        to parent Z_R_PTP_DAMAGEINCIDENTHEADER as _IncHDR  on  $projection.IncidentID = _IncHDR.IncidentID
  association [1]    to Z_I_PTP_DAMAGEINCIDENTHEADER        as _Header  on  $projection.IncidentID = _Header.IncidentID
  association [1]    to I_Product                           as _Product on  $projection.Material = _Product.Product
  association [0..*] to Z_CA_I_USERVH                       as _User    on  _User.PersonFullName is not initial
  association [0..1] to I_MaterialDocumentItem_2            as _matdoc  on  $projection.MaterialDocument     = _matdoc.MaterialDocument
                                                                        and $projection.MaterialDocumentYear = _matdoc.MaterialDocumentYear
{
  key inc_id                                                          as IncidentID,
  key inc_item_no                                                     as ItemNo,
      po_no                                                           as PurchaseOrder,
      po_item                                                         as PurchaseOrderItem,
      so_no                                                           as SalesOrder,
      so_item                                                         as SalesOrderItem,
      del_no                                                          as DeliveryDocument,
      del_item                                                        as DeliveryDocumentItem,
      mat_doc_no                                                      as MaterialDocument,
      mat_doc_yr                                                      as MaterialDocumentYear,
      mat_doc_item                                                    as MaterialDocumentItem,
      matnr                                                           as Material,
      _Product._Text[1:Language=$session.system_language].ProductName as MaterialDesc,
      _Product.Brand                                                  as Brand,
      _Product._BrandText[1:Language=$session.system_language].BrandName,
      color                                                           as Color,
      _Product.SizeOrDimensionText                                    as ProductSize,
      meins                                                           as UoM,
      @Semantics.quantity.unitOfMeasure : 'UoM'
      qty_damaged                                                     as QtyDamaged,
      charg                                                           as Batch,
      venum                                                           as VendorMatNo,
      exidv                                                           as HUId,
      item_damage_code                                                as DamageCode,
      nature_of_damage                                                as DamageDesc,
      is_deleted                                                      as IsDeleted,
      _matdoc.InventoryStockType,
      @Semantics.user.createdBy: true
      createdby                                                       as Createdby,
      _User[1:UserID=$projection.Createdby].PersonFullName            as CreatedbyName,
      @Semantics.systemDateTime.createdAt: true
      createdat                                                       as Createdat,
      @Semantics.user.lastChangedBy: true
      lastchangedby                                                   as Lastchangedby,
      _User[1:UserID=$projection.Lastchangedby].PersonFullName        as LastchangedbyName,
      @Semantics.systemDateTime.lastChangedAt: true
      lastchangedat                                                   as Lastchangedat,
      concat(concat(inc_id, '-'), inc_item_no)                        as AttachmentID,
      _Header.IncidentStatus,

      case
      when _Header.IncidentStatus = 'OPEN' and createdby = $session.user and is_deleted is initial then 'C'
      when _Header.IncidentStatus = 'IN-PROGRESS' and _Header.RespPerson = $session.user and is_deleted is initial then 'C'
      else 'D'
      end                                                             as AttachmentMode,
      inb_del_no                                                      as InboundDelivery,
      inb_del_item                                                    as InboundDeliveryItem,
      oub_del_no                                                      as OutboundDelivery,
      oub_del_item                                                    as OutboundDeliveryItem,

      //Association
      _IncHDR,
      _Product
}
