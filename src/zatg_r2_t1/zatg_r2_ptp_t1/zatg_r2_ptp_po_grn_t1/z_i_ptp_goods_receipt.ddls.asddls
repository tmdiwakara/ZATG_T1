/*-----------------------------------------------------------*
*------------CDS-View Change Tracking PTP-IB-I0006-----------*
*------------------------------------------------------------*
*CDS Name : Z_I_PTP_GOODS_RECEIPT                            *
*CDS Description : Interface view for Goods Receipt create   *
*------------------------------------------------------------*
*Created/Changed by        |  Date      |Change#/Transport   *
*Rishabh Agarwal (TM6751)  |  20250601  | DS4K902231         *
*Description : Initial Development                           *
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface view for GOODS Receipt create'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_I_PTP_GOODS_RECEIPT
  as select from I_DeliveryDocumentItem as item
  inner join I_DeliveryDocument as doc
    on item.DeliveryDocument = doc.DeliveryDocument
{
  key item.DeliveryDocument        as Delivery,
      ltrim(item.Material, '0')    as Material,
      item.Plant,
      item.ReferenceSDDocument     as PurchaseOrder,
      item.DeliveryDocumentItem    as DeliveryItem,
      item.ReferenceSDDocumentItem as PurchaseOrderItem,
      @Semantics.quantity.unitOfMeasure: 'Unit'
      item.ActualDeliveryQuantity  as Quantity,
      item.DeliveryQuantityUnit    as Unit,
      item.StorageLocation,
      doc.SDDocumentCategory       as DocumentCategory

}

