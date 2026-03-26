@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for eCom Cancellations'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #XXL,
    dataClass: #MIXED
}
define view entity Z_I_OTC_EcomCancelOrderData
  as select from    I_SalesDocument               as SalesOrder
    inner join      I_SalesDocumentItem           as SalesItem      on SalesOrder.SalesDocument = SalesItem.SalesDocument
    inner join      I_Plant                       as plant          on SalesItem.Plant = plant.Plant
    left outer join I_SalesDocumentPartner        as SalesDoc       on  SalesOrder.SalesDocument = SalesDoc.SalesDocument
                                                                    and SalesDoc.PartnerFunction = 'AG'
    left outer join I_DeliveryDocumentItem        as DeliveryItem   on  SalesItem.SalesDocument     = DeliveryItem.ReferenceSDDocument
                                                                    and SalesItem.SalesDocumentItem = DeliveryItem.ReferenceSDDocumentItem
    left outer join I_DeliveryDocument            as Delivery       on DeliveryItem.DeliveryDocument = Delivery.DeliveryDocument
    left outer join I_ProductText                 as Material       on  SalesItem.Material = Material.Product
                                                                    and Material.Language  = $session.system_language
  // Additional joins for enhanced status logic
    left outer join Z_I_DeliveryDocumentPartner   as ForwardCarrier on  Delivery.DeliveryDocument      = ForwardCarrier.DeliveryDocument
                                                                    and ForwardCarrier.PartnerFunction = 'FC'
    left outer join I_BillingDocumentItem         as BillingItem    on  SalesItem.SalesDocument     = BillingItem.SalesDocument
                                                                    and SalesItem.SalesDocumentItem = BillingItem.SalesDocumentItem
    left outer join I_BillingDocument             as Invoice        on BillingItem.BillingDocument = Invoice.BillingDocument

  //left outer join Z_I_EWM_OutboundDeliveryStatus as Item           on Delivery.DeliveryDocument = Item.OutboundDelivery
    left outer join Z_I_EWM_OutbDelivOrdItemBasic as Item           on  Delivery.DeliveryDocument      = Item.DeliveryDocumentTrim
                                                                    and DeliveryItem.DelDocItemTrimmed = Item.DeliveryDocumentItemTrim
    left outer join Z_I_EWM_DeliveryStatus        as EWMStatusDGI   on  EWMStatusDGI.DeliveryUUID       = Item.OutboundDeliveryOrderUUID
                                                                    and EWMStatusDGI.DeliveryStatusType = 'DGI'
                                                                    and EWMStatusDGI.EWMDeliveryStatus  = '9'
    left outer join Z_I_EWM_DeliveryStatus        as EWMStatusDPC   on  EWMStatusDPC.DeliveryUUID       = Item.OutboundDeliveryOrderUUID
                                                                    and EWMStatusDPC.DeliveryStatusType = 'DPC'
                                                                    and EWMStatusDPC.EWMDeliveryStatus  = '9'
  //left outer join Z_I_EWM_DeliveryStatus        as EWMStatusDPI   on  EWMStatusDPI.DeliveryUUID       = Item.OutboundDeliveryOrderUUID // Removed join 24-Nov to get highest status of the delivery (Highest line item status)
  //                                                                and EWMStatusDPI.DeliveryItemUUID   = Item.OutboundDeliveryOrderItemUUID // Added 31-Oct
  //                                                                and EWMStatusDPI.DeliveryStatusType = 'DPI'
  //                                                                and EWMStatusDPI.EWMDeliveryStatus  = '9'
    left outer join Z_I_OTC_DeliveryPickPack      as EWMStatusDPI   on EWMStatusDPI.DeliveryUUID = Item.OutboundDeliveryOrderUUID // Added 24-Nov
    left outer join Z_I_EWM_DeliveryStatus        as EWMStatusDPI8  on  EWMStatusDPI8.DeliveryUUID       = Item.OutboundDeliveryOrderUUID
                                                                    and EWMStatusDPI8.DeliveryStatusType = 'DPI'
                                                                    and EWMStatusDPI8.EWMDeliveryStatus  = '1'
    left outer join Z_I_TRIPSHEET_DLVITM_DET      as TRIPSheet9     on  Delivery.DeliveryDocument      = TRIPSheet9.DeliveryDocument
                                                                    and DeliveryItem.DelDocItemTrimmed = TRIPSheet9.DeliveryDocumentItem
                                                                    and (
                                                                       TRIPSheet9.StatusPick           is not null
                                                                       and TRIPSheet9.StatusPick       is not initial
                                                                     ) 
    left outer join z_i_otc_deliverystatus        as lmdstatus      on  lmdstatus.Deliveryno = Delivery.DeliveryDocument
                                                                    and lmdstatus.EventCode  = 'SHP'
  //left outer join Z_I_EWM_DELIVERYPROCESSCODE   as delProCode     on  delProCode.DeliveryUUID           = Item.OutboundDeliveryOrderUUID
  //                                                                and delProCode.DeliveryItemUUID       = Item.OutboundDeliveryOrderItemUUID
  //                                                                and delProCode.EWMDeliveryProcessCode = 'O001'
    left outer join Z_I_OTC_DELIVERYPROCESSCODE   as delProCode     on delProCode.DeliveryUUID = Item.OutboundDeliveryOrderUUID
    left outer join Z_I_OTC_ORDERPAY_SOL          as payment        on SalesOrder.SalesDocument = payment.SalesOrder
    left outer join Z_I_OTC_SOREJECTSTATUS        as rejectSo       on  SalesOrder.SalesDocument    = rejectSo.SalesDocument
                                                                    and SalesItem.SalesDocumentItem = rejectSo.SalesDocumentItem
    left outer join Z_I_OTC_DELLINEQTY            as delLineQty     on Delivery.DeliveryDocument = delLineQty.DeliveryDocument
  //    left outer join Z_I_EWM_OutboundDeliveryStatus as StatusDPC on Delivery.DeliveryDocument = StatusDPI.OutboundDelivery
  //    left outer join Z_I_EWM_OutboundDeliveryStatus as StatusDGI on Delivery.DeliveryDocument = StatusDPI.OutboundDelivery
  association to Z_I_CA_PARAMETER as _StatusText on _StatusText.RicefID = 'OTC-E0020'
{
  key SalesOrder.SalesDocument                                    as SalesOrder,
  key SalesItem.SalesDocumentItem                                 as SalesOrderLineItem,

      // Customer Reference - from sales document header
      SalesOrder.PurchaseOrderByCustomer                          as CustomerReference,

      Delivery.DeliveryDocument,
      // Delivery Information

      case when Delivery.DeliveryDocument is initial or Delivery.DeliveryDocument is null then '0000000000'
      else Delivery.DeliveryDocument
      end                                                         as OutboundDeliveryNumber,

      // Order Journey Status - Enhanced logic based on business requirements
      case
      // 11 - Invoice Generated (Highest Priority)
      //when Invoice.BillingDocument is not null then '11' --@24/10/2025

      // 10 - POD Confirmed
        when Delivery.OverallProofOfDeliveryStatus = 'C' then '09' --10

      // 8 - LMD Picked
        when lmdstatus.EventCode = 'SHP' then '08'

      // 7 - PGI Done
      //        when EWMStatusDGI.DeliveryUUID is not null and EWMStatusDPC.DeliveryUUID is not null and EWMStatusDPI.DeliveryUUID is not null then '07'
      // when EWMStatusDGI.DeliveryUUID is not null then '07'
      //Store PGI Indentification
      when plant.PlantCategory = 'A' and Delivery.OverallGoodsMovementStatus = 'C' then '07'
      //Ware house PGI Identification
      //DeliveryStatusType is used due to UUID is not suppoted for conditions
      when plant.PlantCategory = 'B' and ( EWMStatusDGI.DeliveryStatusType is not null and EWMStatusDGI.DeliveryStatusType is not initial ) and delProCode.DeliveryUUID is null then '07'
      //Store 5,6 packing / picking Done
      when plant.PlantCategory = 'A' and Delivery.OverallPickingStatus = 'C' then '06'
      //Ware house 5, 6 Packing / Picking Done
      //when plant.PlantCategory = 'B' and TRIPSheet9.StatusPick = '9' and ( delProCode.EWMDeliveryProcessCode is null or delProCode.EWMDeliveryProcessCode is initial ) then '06'
      when plant.PlantCategory = 'B' and ( EWMStatusDPI.DeliveryStatusType is not null and EWMStatusDPI.DeliveryStatusType is not initial ) and ( delProCode.EWMDeliveryProcessCode is null or delProCode.EWMDeliveryProcessCode is initial ) then '06'
      //Store  picking not Initiated
      when plant.PlantCategory = 'A' and Delivery.OverallPickingStatus <> 'C' and ( delLineQty.DelQuantity <> 0 ) and ( rejectSo.SalesDocument is initial or rejectSo.SalesDocument is null ) then '04'
      //Ware house picking not Initiated
      //when plant.PlantCategory = 'B' and TRIPSheet9.StatusPick = '1' and ( delProCode.EWMDeliveryProcessCode is null or delProCode.EWMDeliveryProcessCode is initial ) then '04'
      when plant.PlantCategory = 'B' and ( EWMStatusDPI8.DeliveryStatusType is not null and EWMStatusDPI8.DeliveryStatusType is not initial ) and ( delProCode.EWMDeliveryProcessCode is null or delProCode.EWMDeliveryProcessCode is initial ) then '04'

      // 6 - Packing Done
      //  when EWMStatusDGI.DeliveryUUID is null and EWMStatusDPC.DeliveryUUID is not null and EWMStatusDPI.DeliveryUUID is not null  then '06'

      // 5 - Picking Done
      //  when EWMStatusDGI.DeliveryUUID is null and EWMStatusDPC.DeliveryUUID is null and EWMStatusDPI.DeliveryUUID is not null  then '05'

      // - Picking not initiated
      //  when EWMStatusDGI.DeliveryUUID is null and EWMStatusDPC.DeliveryUUID is null and EWMStatusDPI8.DeliveryUUID is not null  then '04' //check status with Sahan

      // 4 - Sent Shipment Details to LMD (Forward Carrier exists)
      //  when ForwardCarrier.PartnerFunction is not null and ForwardCarrier.PartnerFunction <> 'FC' then '04'

      // 3 - OBD Created (Delivery exists)
        when plant.PlantCategory = 'A' and Delivery.DeliveryDocument is not null and ( rejectSo.SalesDocument is initial or rejectSo.SalesDocument is null ) then '03'
        when plant.PlantCategory = 'B' and Delivery.DeliveryDocument is not null and ( delProCode.EWMDeliveryProcessCode is null or delProCode.EWMDeliveryProcessCode is initial ) then '03'


      // 1 - Order Created (Default for all valid sales orders)
       when rejectSo.SalesDocument  is not initial then '00'
       when (payment.FiDocnumber is not null and payment.FiDocnumber is not initial ) then '02'
        else '01'
      end                                                         as OrderJourneyStatus,

      // temp column

      //


      // Source Location
      SalesItem.Plant                                             as SourceLocation,

      // Product Information
      SalesItem.Material                                          as Material,
      Material.ProductName                                        as ProductDescription,

      // Quantity Information
      @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      SalesItem.OrderQuantity                                     as OrderQuantity,
      SalesItem.OrderQuantityUnit                                 as OrderQuantityUnit,

      // Additional fields for context
      SalesOrder.SalesDocumentDate                                as OrderDate,
      SalesOrder.SalesOrganization                                as SalesOrganization,
      SalesOrder.DistributionChannel                              as DistributionChannel,
      SalesOrder.SoldToParty                                      as SoldToParty,
      SalesOrder.SalesDocumentType                                as OrderType,
      SalesOrder.OverallSDProcessStatus                           as OverallProcessingStatus,

      // Delivery status for journey calculation
      Delivery.OverallGoodsMovementStatus                         as DeliveryProcessingStatus,
      Delivery.ActualGoodsMovementDate                            as ActualGoodsMovementDate,
      Delivery.OverallProofOfDeliveryStatus                       as PODStatus,

      // Additional status fields for debugging
      ForwardCarrier.PartnerFunction                              as ForwardCarrierPartner,
      Invoice.BillingDocument                                     as InvoiceNumber,
      Invoice.BillingDocumentDate                                 as InvoiceDate,
      concat(SalesOrder.SalesDocument, Delivery.DeliveryDocument) as CancelReference,
      payment.FiDocnumber,
      case
      when payment.FiDocnumber is initial or payment.FiDocnumber is null then cast('' as abap_boolean )
      else cast('X' as abap_boolean )
      end                                                         as IsPrepayment,
      case
      when lmdstatus.EventCode  = 'SHP' then cast('X' as abap_boolean )
      else cast('' as abap_boolean )
      end                                                         as IslmdPicked,
      plant.Plant,
      plant.PlantName,
      Delivery.ZZ1_FULLFILMENT_ID_DLH                             as FullfilmentId,
      case
      when ( Delivery.DistrStatusByDecentralizedWrhs  = 'A' or Delivery.DistrStatusByDecentralizedWrhs is initial or Delivery.DistrStatusByDecentralizedWrhs is null ) then cast('' as abap_boolean )
      else cast('X' as abap_boolean )
      end                                                         as isEWMDistributed,
      _StatusText
}
where
     SalesOrder.SDDocumentCategory = 'C'
  or SalesOrder.SDDocumentCategory = 'H' // Sales orders & Return Orders only
