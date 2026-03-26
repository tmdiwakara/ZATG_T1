/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_R_PTP_OPEN_PO                                  *
*CDS Description : Root view for Open PO                     *
*------------------------------------------------------------*
*Created/Changed by        |  Date      |Change#/Transport   *
*Rishabh Agarwal (TM6751)  |  20250601  | DS4K901619         *
*Description : ROot view to get relevant views together      *
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Open PO fetch for IBD creation-Root view'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #XL,
    dataClass: #MIXED
}

define root view entity Z_R_PTP_OPEN_PO
  as select from Z_I_PTP_OPEN_PO

{
  key    cast('' as char30 )                           as Dummy,
  key    PurchaseOrder,
  key    OrdItm,
  key    Material,

         //  key cast( ' ' as abap.char(10) )                  as SerialNo,
         //  key cast( ' ' as abap.char(30) )                  as HuExternalID,
         cast( ' ' as abap.char(40) )                  as ContainerId,
         cast( ' ' as abap.char(8) )                   as DeliveryDate,
         cast( ' ' as abap.char(35) )                  as BillOfLading,
         cast( ' ' as abap.char(40) )                  as InvoiceRefNo,
         cast( ' ' as abap.char(35) )                  as BillOfEntry,
         cast( ' ' as abap.char(2) )                   as ModeOfShip,
         cast( ' ' as abap.char(35) )                  as DeclarationNo,
         EAN11,
         COO,
         cast( ' ' as abap.char(10) )                  as SerialNo,
         supplier,
         PurchGrp,
         Brand,
         MaterialDesc,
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
         cast( PODelDate as abap.char(8) )             as PODelDate,
         //            PODelDate,
         ItmDeletionInd,
         IsCompletelyDelivered,
         ConfirmationKey,
         _lfa1.OrganizationBPName1                     as SupplierName,
         _t024.PurchasingGroupName                     as PurchGrpName,

         _PurchaseOrder.PurchaseOrderType              as PoType,
         _PurchaseOrder.PurchasingOrganization         as PurchOrg,
         _PurchaseOrder.PurchasingDocumentDeletionCode as HeaderDeletionInd,
         _PurchaseOrder.ReleaseCode                    as ReleaseCode,
         _PurchaseOrder.CreationDate                   as DocDate,
         _PurchaseOrder.CreatedByUser                  as CreatedBy,
//         _maritc.TrdClassfctnNmbr                      as HTSCode,
         _eina.SupplierMaterialNumber                  as VPN,


         cast( ' ' as abap.char(30) )                  as HuExternalID,
         cast( ' ' as abap.char(16) )                  as PackingQty,
         /* Associations */
         _PurchaseOrder,
         _PurOrdAcctAssignment,
         _PurOrdScheduleLine


}
where
  (
           BalanceQty                     > 0
    or(
           BalanceQty                     = 0
      and(
           UnlimitedOverdeliveryIsAllowed is not initial
        or OverdelivTolrtdLmtRatioInPct   is not initial
      )
    )
  )
//  BalanceQty > 0
//  _tunos.TrdClassfctnNmbrSchm = _maritc.TrdClassfctnNmbrSchm
