@EndUserText.label: 'Home Delivery Projection'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions : true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_HOME_DELEVERY_P
  provider contract transactional_query as projection on Z_R_OTC_HOME_DELEVERY
{
    key SalesOrder,
    key ItemNo,
    @ObjectModel.text.element: [ 'ItemCategoryName' ]
    ItemCategory,
    ItemCategoryName,
    DocumentDate,
    CustomerPONumber,
    @ObjectModel.text.element: [ 'SalesDocumentTypeName' ]
    SalesDocumentType,
    SalesDocumentTypeName,
    @ObjectModel.text.element: [ 'SubOrderTypeDesc' ]
    SubOrderType,
    SubOrderTypeDesc,
    SoldToParty,
    SoldToPartyName,
    SoldToPartyAddress,
    SoldToMobile,
    SoldToEmail,
    ShipToParty,
    ShipToPartyName,
    ShipToPartyAddress,
    ShipToMobile,
    ShipToEmail,
    CreatedOn,
    @ObjectModel.text.element: [ 'CreatedbyName' ]
    CreatedBy,
    CreatedbyName,
    @ObjectModel.text.element: [ 'SalesOrganizationName' ]
    SalesOrganization,
    SalesOrganizationName,
    @ObjectModel.text.element: [ 'DistributionChannelName' ]
    DistributionChannel,
    DistributionChannelName,
    ArticleCode,
    ArticleName,
    ArticleDescription,
    @ObjectModel.text.element: [ 'BrandName' ]
    Brand,
    BrandName,
    @ObjectModel.text.element: [ 'ProductGroupName' ]
    MaterialGroupCode,
    ProductGroupName,
    SalesUnit,
    SOQty,
    DeliveredQty,
    AvailableQty,
    UoM,
    @ObjectModel.text.element: [ 'PlantName' ]
    Site,
    PlantName,
    @ObjectModel.text.element: [ 'ShippingPointName' ]
    ShippingPoint,
    ShippingPointName,
    Currency,
    GrossAmount,
    DiscountAmount,
    NetAmount,
    TaxAmount,
    TotalAmountWithTax,
    @ObjectModel.text.element: [ 'ReturnReasonName' ]
    ReasonForRejection,
    ReturnReasonName,
    RequirementSegment,
    Season,
    SeasonYear,
    @ObjectModel.text.element: [ 'DeliveryBlockReasonText' ]
    DeliveryBlock,
    DeliveryBlockReasonText,
    @ObjectModel.text.element:['BillingBlockReasonDescription']
    BillingBlock,
    BillingBlockReasonDescription,
    @ObjectModel.text.element: [ 'OverallCredStatDesc' ]
    OverallCredStat,
    OverallCredStatDesc,
    @ObjectModel.text.element: [ 'OverallStatusDesc' ]
    OverallStatus,
    OverallStatusDesc,
    DeliveryDocNum as OutboundDelivery,
    DeliveryItemNum,
    @ObjectModel.text.element: [ 'DeliveryPickingStatusDesc' ]
    DeliveryPickingStatus,
    DeliveryPickingStatusDesc,
    @ObjectModel.text.element: [ 'DeliveryPGIStatusDesc' ]
    DeliveryPGIStatus,
    DeliveryPGIStatusDesc,
    PGIDocNumber,
    ActualPGIDate,
    @ObjectModel.text.element: [ 'PODStatusDesc' ]
    PODStatus,
    PODStatusDesc,
    PODDoc,
    PODDate,
    PurchaseRequisition,
    PurchaseOrder,
    GoodsReceipt,
    GRPostingDate,
    APInvPostingDate,
    CustInvNumber,
    BillingDate,
    InvCancelStatus,
    CancelledInvoiceNumber,
    AccReleaseStatus,
    FulfillmentID,
    FareyeStatus,
    PartialCancellation,
    CustomerID,
    Payment_Mode,
    PickupTaskFlag,
    SpecialInstruction,
    ImmediateRefund,
    DeliveryTime,
    GiftWrapID,
    BonusProduct,
    GiftItem,
    StrictQC,
    @ObjectModel.text.element: [ 'DigitallocationDesc' ]
    Digitallocation,
    DigitallocationDesc,
    StoreVendor,
    PromotionID,
    PackageType,
    ShipmentID,
    CustomerGroupIn,
    AWBNumber,
    CustomReturnAWB,
    DeclarationNo,
    PLTTrading,
    ZZone,
    ContainerQty,
    PackerName,
    PackerID,
    PackingEndDate,
    PackingTime,
    PackStation,
    PackingEndTime,
    PackingDate,
    ContainerID
}
