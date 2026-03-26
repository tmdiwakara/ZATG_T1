@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'e-Com returnssummary view'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_ECOM_RETURNS as select from I_SalesDocumentItem as _Item
association [0..1] to I_SalesDocument as _SalesDoc
      on _SalesDoc.SalesDocument = _Item.SalesDocument
    association [0..1] to Z_I_OTC_SALESITM_EX as _ItemEx 
        on _ItemEx.SalesDocument = _Item.SalesDocument and _ItemEx.SalesDocumentItem = _Item.SalesDocumentItem
    association [0..1] to Z_I_OTC_SALESDOC_EX as _SalesDocEx 
        on _SalesDocEx.SalesDocument = _Item.SalesDocument
    association [0..1] to I_SalesDocumentPartner as _Customer
      on _Customer.SalesDocument = _Item.SalesDocument
     and _Customer.PartnerFunction = 'AG'
    association [0..1] to Z_I_OTC_ADRC as _SoldToAddress 
      on _SoldToAddress.SalesDocumentID = $projection.ReturnOrder and _SoldToAddress.PartnerFunction = 'AG'
    association [0..1] to Z_I_OTC_ADRC as _ShipToAddress 
      on _ShipToAddress.SalesDocumentID = $projection.ReturnOrder and _ShipToAddress.PartnerFunction = 'WE'
      association [0..1] to Z_I_OTC_ADRC as _CustomerToAddress 
      on _CustomerToAddress.SalesDocumentID = $projection.ReturnOrder and _CustomerToAddress.PartnerFunction = 'AG'
      association [0..*] to Z_CA_I_USERVH       as _User         on _User.PersonFullName is not initial
      association [0..*] to Z_I_OTC_ARETMAN as _AdvReturn on _AdvReturn.DocumentNumber = _Item.SalesDocument  and _AdvReturn.sItemDoc = $projection.sDocItem
{
     /* Keys */
  key _Item.SalesDocument                         as ReturnOrder,
  key _Item.SalesDocumentItem                     as ItemNo,
  cast( ltrim( _Item.SalesDocumentItem, '0' ) as abap.numc(6) ) as sDocItem,
  _SalesDoc.SalesDocumentType as ReturnOrderType,
  _SalesDoc._SalesDocumentType._Text[1:Language=$session.system_language].SalesDocumentTypeName as SalesDocumentTypeName,
  _SalesDoc.PurchaseOrderByCustomer as CustomerRef,
  _SalesDoc.SalesDocumentDate as DocumentDate,
  _SalesDoc.SDDocumentCategory as DocumentCategory,
  _Item.SoldToParty , 
  _Item.ShipToParty,
  _SalesDoc.CreationDate,
  _Item.CreatedByUser,
  _User[1:UserID=$projection.CreatedByUser].PersonFullName         as CreatedbyName,
  _SalesDoc.SalesOrganization,
  _SalesDoc._SalesOrganization._Text[1:Language = $session.system_language ].SalesOrganizationName,
  _SalesDoc.DistributionChannel,
  _SalesDoc._DistributionChannel._Text[1:Language = $session.system_language ].DistributionChannelName,
  cast('' as abap.char( 10 )) as NextFollowUpActivity,
  _SalesDoc.ReferenceSDDocument,
  _Item.ReferenceSDDocumentItem,
  _Customer.Customer,
  cast('' as abap.char( 10 )) as RefundType,
  cast('' as abap.char( 10 )) as RefundControl,
  cast('' as abap.char( 10 )) as Plant,
  _ItemEx.StrictQC as StricQc,
  _SalesDocEx.SpecialInstruction,
  _SalesDocEx.PickupTaskFlag,
  _SalesDocEx.ImmediateRefund,
    _SoldToAddress,
    _ShipToAddress,
    _Customer,
    _CustomerToAddress,
    _AdvReturn
}
