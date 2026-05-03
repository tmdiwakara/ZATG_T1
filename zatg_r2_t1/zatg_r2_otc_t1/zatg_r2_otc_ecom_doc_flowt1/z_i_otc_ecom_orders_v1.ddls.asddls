@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'e-Com orders summary view'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_ECOM_ORDERS_V1 as select distinct from I_SalesDocumentItem as _Item
    
    association [0..1] to I_SalesDocument as _SalesDoc
      on _SalesDoc.SalesDocument = _Item.SalesDocument
    association [0..1] to Z_I_OTC_SALESITM_EX as _ItemEx 
        on _ItemEx.SalesDocument = _Item.SalesDocument and _ItemEx.SalesDocumentItem = _Item.SalesDocumentItem
    association [0..1] to Z_I_OTC_SALESDOC_EX as _SalesDocEx 
        on _SalesDocEx.SalesDocument = _Item.SalesDocument
    association [0..1] to I_SalesDocumentPartner as _SoldTo
      on _SoldTo.SalesDocument = _Item.SalesDocument
     and _SoldTo.PartnerFunction = 'AG'
    association [0..1] to I_SalesDocumentPartner as _ShipTo
      on _ShipTo.SalesDocument = _Item.SalesDocument
     and _ShipTo.PartnerFunction = 'WE'
    association [0..1] to Z_I_OTC_ADRC as _SoldToAddress 
      on _SoldToAddress.SalesDocumentID = $projection.SalesOrder and _SoldToAddress.PartnerFunction = 'AG'
    association [0..1] to Z_I_OTC_ADRC as _ShipToAddress 
      on _ShipToAddress.SalesDocumentID = $projection.SalesOrder and _ShipToAddress.PartnerFunction = 'WE'
    association [0..1] to I_Product as _Product
      on _Product.Product = _Item.Material
    association [0..*] to I_SalesDocumentScheduleLine as _ScheduleLine
      on _ScheduleLine.SalesDocument = _Item.SalesDocument
     and _ScheduleLine.SalesDocumentItem = _Item.SalesDocumentItem
    association [0..*] to I_DeliveryDocumentItem as _DeliveryItem
      on _DeliveryItem.ReferenceSDDocument = _Item.SalesDocument
     and _DeliveryItem.ReferenceSDDocumentItem = _Item.SalesDocumentItem
    association [0..1] to Z_I_OTC_DELIVERY_EX as _DeliveryEx
        on _DeliveryEx.DeliveryDocument = $projection.DeliveryDocNum
    association [0..*] to Z_I_OTC_DELIVERYITM_EX as _DeliveryItemEx 
        on _DeliveryItemEx.DeliveryDocument = $projection.DeliveryDocNum and _DeliveryItemEx.DeliveryDocumentItem = $projection.DeliveryItemNum
    association [0..*] to I_BillingDocumentItem as _BillingItem
      on _BillingItem.ReferenceSDDocument = _Item.SalesDocument
     and _BillingItem.ReferenceSDDocumentItem = _Item.SalesDocumentItem
    association [0..1] to Z_I_OTC_DELSHIPSTATU as _DelShipStatus on _DelShipStatus.DeliveryNo = $projection.DeliveryDocNum
    association [0..1] to z_i_podstatus as _PODSTATUs on _PODSTATUs.Value = $projection.PODStatus
    association [0..*] to Z_I_OTC_DOCFLOW as _DocFlowPGIDoc on _DocFlowPGIDoc.vbtyp_n = 'R' and _DocFlowPGIDoc.vbelv = _Item.SalesDocument and _DocFlowPGIDoc.posnv = _Item.SalesDocumentItem
    association [0..*] to Z_CA_I_USERVH       as _User         on _User.PersonFullName is not initial
    association [0..*] to Z_I_OTC_DOCFLOW as _DocFlow on _DocFlow.vbeln is not initial
    association [0..1] to Z_I_OTC_PLANTVH as _DigiPlant on _DigiPlant.Plant is not initial
{
  /* Keys */
  key _Item.SalesDocument                         as SalesOrder,
  key _Item.SalesDocumentItem                     as ItemNo,

  /* Header & Item */
  _Item.SalesDocumentItemCategory                              as ItemCategory,
   _Item._ItemCategory._Text[1:Language=$session.system_language].SalesDocumentItemCategoryName as ItemCategoryName ,
  _SalesDoc.SalesDocumentDate                    as DocumentDate,
 _SalesDocEx.CustomerReference         as CustomerPONumber,
  _SalesDoc.SalesDocumentType                    as SalesDocumentType,
  _SalesDoc._SalesDocumentType._Text[1:Language=$session.system_language].SalesDocumentTypeName as SalesDocumentTypeName,
  _SalesDoc.CustomerPurchaseOrderType                 as SubOrderType,    
  _SalesDoc._CustomerPurchaseOrderType._Text[1:Language=$session.system_language].CustomerPurchaseOrderTypeDesc as  SubOrderTypeDesc,   

  /* Sold-to */
  _SalesDoc.SoldToParty                          as SoldToParty,
  /*_SoldTo.AddressID as SoldToAddressID,
  _SoldTo.FullName                    as SoldToPartyName,
  _SoldTo.AddressStreetName as SoldToPartyAddress,
  _SoldTo.AddressPhoneNumber as SoldToMobile,
  _SoldTo.EmailAddress as SoldToEmail,*/

  /* Ship-to */
  _Item.ShipToParty                               as ShipToParty,
 /* _ShipTo.AddressID as ShipToAddressID,
  _ShipTo.FullName                    as ShipToPartyName,
  _ShipTo.AddressStreetName                      as ShipToPartyAddress,
  _ShipTo.AddressPhoneNumber as ShipToMobile,
  _ShipTo.EmailAddress as ShipToEmail,*/


  /* Audit & Org */
  _SalesDoc.CreationDate                         as CreatedOn,
  _Item.CreatedByUser                             as CreatedBy,
  _User[1:UserID=$projection.Createdby].PersonFullName         as CreatedbyName,
  _SalesDoc.SalesOrganization                    as SalesOrganization,
  _SalesDoc._SalesOrganization._Text[1:Language = $session.system_language ].SalesOrganizationName,
  _SalesDoc.DistributionChannel                  as DistributionChannel,
  _SalesDoc._DistributionChannel._Text[1:Language = $session.system_language ].DistributionChannelName,
  /* Article & Amounts */
  _Item.Material                                  as ArticleCode,
  _Item.SalesDocumentItemText                        as ArticleName,            /* or _Product.ProductName if needed */
  _ItemEx.ArticleDescription as ArticleDescription,
  _Item._Product.Brand as Brand,
  _Item._Product._Brand[1:Brand = Brand]._Text[1:Language = $session.system_language ].BrandName,
  _Product.ProductGroup                          as MaterialGroupCode,      /* material group */
  _Product._ProductGroupText_2[1:Language =$session.system_language ].ProductGroupName, 
  _Item.OrderQuantityUnit                                 as SalesUnit,
  @Semantics.quantity.unitOfMeasure: 'SalesUnit'
  _Item.OrderQuantity                             as SOQty,
  @Semantics.quantity.unitOfMeasure: 'UoM'
  _ScheduleLine[1: ScheduleLine = '0001' ].DeliveredQuantityInBaseUnit      as DeliveredQty,
  @Semantics.quantity.unitOfMeasure: 'UoM'
  _ScheduleLine.OpenConfdDelivQtyInBaseUnit      as AvailableQty,            /* source not available in released views */
  _Item.BaseUnit                                  as UoM,
  _Item.Plant                                     as Site,
  _Item._Plant[1:Language = $session.system_language ].PlantName,
  _Item.ShippingPoint                             as ShippingPoint,
  _Item._ShippingPoint._Text[1: Language = $session.system_language ].ShippingPointName,
  _Item.TransactionCurrency                       as Currency,
  @Semantics.amount.currencyCode: 'Currency'
  _Item.Subtotal1Amount                               as GrossAmount,
  @Semantics.amount.currencyCode: 'Currency'
  _Item.Subtotal2Amount                            as DiscountAmount,
  @Semantics.amount.currencyCode: 'Currency'
  _Item.NetPriceAmount                                 as NetAmount,
  @Semantics.amount.currencyCode: 'Currency'
  _Item.TaxAmount                                 as TaxAmount,
  @Semantics.amount.currencyCode: 'Currency'
  _Item.Subtotal4Amount                               as TotalAmountWithTax,
  _Item.SalesDocumentRjcnReason                           as ReasonForRejection,
  _Item._ReturnReason._Text[1: Language = $session.system_language ].ReturnReasonName,
  _Item.RequirementSegment                        as RequirementSegment,
  _Item.ProductSeason as Season, 
  _Item.ProductSeasonYear as SeasonYear,
  /* Blocks & Status */
  _SalesDoc.DeliveryBlockReason                  as DeliveryBlock,
  _SalesDoc._DeliveryBlockReason._Text[1: Language = $session.system_language ].DeliveryBlockReasonText,
  _SalesDoc.HeaderBillingBlockReason                   as BillingBlock,
  _SalesDoc._HeaderBillingBlockReason._Text[1: Language = $session.system_language ].BillingBlockReasonDescription,
  _SalesDoc.TotalCreditCheckStatus                         as OverallCredStat,
  _SalesDoc._TotalCreditCheckStatus._Text[1: Language = $session.system_language ].TotalCreditCheckStatusDesc as OverallCredStatDesc,
  _SalesDoc.HdrGeneralIncompletionStatus              as OverallStatus,
  _SalesDoc._HdrGeneralIncompletionStatus._Text[1: Language = $session.system_language ].HdrGenIncompletionStatusDesc as OverallStatusDesc,

  /* Delivery */
  _DeliveryItem.DeliveryDocument                 as DeliveryDocNum,
  _DeliveryItem.DeliveryDocumentItem             as DeliveryItemNum,
  _DeliveryItem.PickingStatus                    as DeliveryPickingStatus,
  _DeliveryItem._PickingStatus._Text[1: Language = $session.system_language ].PickingStatusName as DeliveryPickingStatusDesc,
  _DeliveryItem.GoodsMovementStatus              as DeliveryPGIStatus,
  _DeliveryItem._GoodsMovementStatus._Text[1: Language = $session.system_language ].GoodsMovementStatusDesc as DeliveryPGIStatusDesc,
  cast('' as abap.char(10)) as PGIDocNumber,
  _DeliveryItem._DeliveryDocument.ActualGoodsMovementDate as ActualPGIDate,
  _DeliveryItem._DeliveryDocument.ProofOfDeliveryDate as PODDate,
  _DeliveryItem.ProofOfDeliveryStatus as PODStatus,
  //_DeliveryItem._ProofOfDeliveryStatus._Text[1: Language = $session.system_language ].ProofOfDeliveryStatusDesc as PODStatusDesc,
  cast('' as abap.char(60)) as PODStatusDesc,
  cast('' as abap.char(10))         as PODDoc,

  /* Procurement (Wholesale-only) — best-effort mapping */
  _ScheduleLine.PurchaseRequisition              as PurchaseRequisition,
  _Item.PurchaseOrderByCustomer               as PurchaseOrder,
  _DeliveryItem.DeliveryDocument            as GoodsReceipt,
  _DeliveryItem._DeliveryDocument.ActualGoodsMovementDate as GRPostingDate,
  _BillingItem._BillingDocument.CreationDate as APInvPostingDate,

  /* Billing */
  _BillingItem.BillingDocument                   as CustInvNumber,
  cast('' as abap.char(10))                      as CustInvItem,
  _BillingItem._BillingDocument.BillingDocumentDate as BillingDate,
  case when _BillingItem._BillingDocument.CancelledBillingDocument is not null then 'X' else '' end as InvCancelStatus,
  _BillingItem._BillingDocument.CancelledBillingDocument as CancelledInvoiceNumber,
  _BillingItem._BillingDocument.AccountingTransferStatus as AccReleaseStatus,
  
  _DelShipStatus,
  _SoldToAddress,
  _ShipToAddress,
  _DeliveryEx,
  _SalesDoc,
  _SalesDocEx,
  _ItemEx,
  _DeliveryItemEx,
  _DocFlow,
  _DigiPlant,
  _PODSTATUs,
  _DocFlowPGIDoc
}
