@EndUserText.label: 'pROJECTION OF ecom return'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions : true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_ECOM_RETURNS_P
  provider contract transactional_query as projection on Z_R_ECOM_RETURNS
{
    key ReturnOrder as CustomerReturn,
    key ItemNo,
    @ObjectModel.text.element: [ 'SalesDocumentTypeName' ]
    ReturnOrderType,
    SalesDocumentTypeName,
    CustomerRef,
    DocumentDate,
    DocumentCategory,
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
    CreationDate,
    @ObjectModel.text.element: [ 'CreatedbyName' ]
    CreatedByUser,
    CreatedbyName,
    @ObjectModel.text.element: [ 'SalesOrganizationName' ]
    SalesOrganization,
    SalesOrganizationName,
    @ObjectModel.text.element: [ 'DistributionChannelName' ]
    DistributionChannel,
    DistributionChannelName,
    NextFollowUpActivity,
    ReferenceSDDocument,
    ReferenceSDDocumentItem,
    @ObjectModel.text.element: [ 'CustomerName' ]
    Customer,
    CustomerName,
    CustomerAddress,
    @ObjectModel.text.element: [ 'RefundTypeDesc' ]
    RefundType,
    RefundTypeDesc,
    @ObjectModel.text.element: [ 'RefundControlDesc' ]
    RefundControl,
    RefundControlDesc,
    Plant,
    StricQc,
    SpecialInstruction,
    PickupTaskFlag,
    ImmediateRefund
}
