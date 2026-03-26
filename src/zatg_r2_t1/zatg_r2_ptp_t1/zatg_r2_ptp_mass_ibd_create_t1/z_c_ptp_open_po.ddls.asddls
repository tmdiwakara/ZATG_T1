/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_C_PTP_OPEN_PO                                  *
*CDS Description : Interface view for Open PO                *
*------------------------------------------------------------*
*Created/Changed by        |  Date      |Change#/Transport   *
*Rishabh Agarwal (TM6751)  |  20250601  | DS4K901619         *
*Description : Projection view to get relevant field for app *
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Open PO'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #XL,
    dataClass: #MIXED
}

define root view entity Z_C_PTP_OPEN_PO
  provider contract transactional_query
  as projection on Z_R_PTP_OPEN_PO
{
  key    Dummy,
  key    PurchaseOrder,
  key    OrdItm,
  key    Material,
         //  @UI.hidden: true

         //  key SerialNo,
         //  key HuExternalID,
         ContainerId,
         DeliveryDate,
         BillOfLading,
         InvoiceRefNo,
         BillOfEntry,
         ModeOfShip,
         DeclarationNo,
         EAN11,
         //      HTSCode,
         //      COO,
         SerialNo,
         supplier,
         PurchGrp,
         Brand,
         MaterialDesc,
         VPN,
         Color,
         Size1,
         ProductSeason,
         ProductCollection,
         Plant,
         PlantDesc,
         Sloc,
         SlocName,
         Currency,
         @Semantics.amount.currencyCode: 'Currency'
         NetPrice,
         QuantityUnit,
         @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
         OrderQty,
         @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
         OpenQty,
         @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
         BalanceQty,
         PODelDate,
         ItmDeletionInd,
         IsCompletelyDelivered,
         SupplierName,
         PurchGrpName,
         PoType,
         PurchOrg,
         HeaderDeletionInd,
         ReleaseCode,
         DocDate,
         CreatedBy,
         HuExternalID,
         PackingQty
}
where
  (
         ItmDeletionInd        is initial
    and  HeaderDeletionInd     is initial
    and  IsCompletelyDelivered is initial
    and(
         ReleaseCode           = 'G'
      or ReleaseCode           = 'R'
      or ReleaseCode           = ''
    )
    and  ConfirmationKey       is not initial
  );
