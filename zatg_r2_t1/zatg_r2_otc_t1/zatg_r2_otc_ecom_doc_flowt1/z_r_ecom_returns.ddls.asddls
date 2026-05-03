@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Ecom returns root'
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_ECOM_RETURNS as select from Z_C_OTC_ECOM_RETURNS
{
   key ReturnOrder,
   key ItemNo,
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
   CreatedByUser,
   CreatedbyName,
   SalesOrganization,
   SalesOrganizationName,
   DistributionChannel,
   DistributionChannelName,
   NextFollowUpActivity,
   ReferenceSDDocument,
   ReferenceSDDocumentItem,
   Customer,
   CustomerName,
   CustomerAddress,
   RefundType,
   RefundTypeDesc,
   RefundControl,
   RefundControlDesc,
   Plant,
   StricQc,
   SpecialInstruction,
   PickupTaskFlag,
   ImmediateRefund,
   /* Associations */
   _Customer,
   _ShipToAddress,
   _SoldToAddress
}
