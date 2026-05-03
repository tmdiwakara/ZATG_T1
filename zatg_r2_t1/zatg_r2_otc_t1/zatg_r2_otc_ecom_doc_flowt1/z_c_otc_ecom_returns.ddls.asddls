@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Ecom Returns'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_OTC_ECOM_RETURNS as select from Z_I_OTC_ECOM_RETURNS as _Orders
inner join Z_I_RETURN_ORDER_TYPE as b on b.OrderType = _Orders.ReturnOrderType
{
    key _Orders.ReturnOrder,
    key _Orders.ItemNo,
    _Orders.ReturnOrderType,
    _Orders.SalesDocumentTypeName,
    _Orders.CustomerRef,
    _Orders.DocumentDate,
    _Orders.DocumentCategory,
    _Orders.SoldToParty,
    concat_with_space( concat_with_space( concat_with_space(_Orders._SoldToAddress.name1, _Orders._SoldToAddress.name2, 1 ),_Orders._SoldToAddress.name3,1),_Orders._SoldToAddress.name4, 1)   as SoldToPartyName,
    concat_with_space( concat_with_space(_Orders._SoldToAddress.street, _Orders._SoldToAddress.str_suppl1, 1 ),_Orders._SoldToAddress.str_suppl2,1) as SoldToPartyAddress,
    _Orders._SoldToAddress.tel_number as SoldToMobile,
   _Orders._SoldToAddress.smtp_addr as  SoldToEmail,
    _Orders.ShipToParty,
    concat_with_space( concat_with_space( concat_with_space(_Orders._ShipToAddress.name1, _Orders._ShipToAddress.name2, 1 ),_Orders._ShipToAddress.name3,1),_Orders._ShipToAddress.name4, 1)   as ShipToPartyName,
    concat_with_space( concat_with_space(_Orders._ShipToAddress.street, _Orders._ShipToAddress.str_suppl1, 1 ),_Orders._ShipToAddress.str_suppl2,1) as ShipToPartyAddress,
    _Orders._ShipToAddress.tel_number as ShipToMobile,
   _Orders._ShipToAddress.smtp_addr as  ShipToEmail,
    _Orders.CreationDate,
    _Orders.CreatedByUser,
    _Orders.CreatedbyName,
    _Orders.SalesOrganization,
    _Orders.SalesOrganizationName,
    _Orders.DistributionChannel,
    _Orders.DistributionChannelName,
    _Orders._AdvReturn.NextFollowUpActivity,
    _Orders.ReferenceSDDocument,
    _Orders.ReferenceSDDocumentItem,
    _Orders.Customer,
    concat_with_space( concat_with_space( concat_with_space(_Orders._CustomerToAddress.name1, _Orders._CustomerToAddress.name2, 1 ),_Orders._CustomerToAddress.name3,1),_Orders._CustomerToAddress.name4, 1)   as CustomerName,
    concat_with_space( concat_with_space(_Orders._CustomerToAddress.street, _Orders._CustomerToAddress.str_suppl1, 1 ),_Orders._CustomerToAddress.str_suppl2,1) as CustomerAddress,
    _Orders._AdvReturn.RefundType,
    _Orders._AdvReturn.RefundTypeDesc,
    _Orders._AdvReturn.RefundControl,
    _Orders._AdvReturn.RefundControlDesc,
    //_Orders.Plant,
    _Orders._AdvReturn.Plant,
    _Orders.StricQc,
    _Orders.SpecialInstruction,
    _Orders.PickupTaskFlag,
    _Orders.ImmediateRefund,
    /* Associations */
    _Orders._Customer,
    _Orders._ShipToAddress,
    _Orders._SoldToAddress
}
