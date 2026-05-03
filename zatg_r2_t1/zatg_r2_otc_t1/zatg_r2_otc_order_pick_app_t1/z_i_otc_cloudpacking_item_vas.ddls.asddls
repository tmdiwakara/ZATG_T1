/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_CLOUDPACKING_ITEM_VAS----------------------------------*
*CDS Description : Item VAS details for Cloud Packing App------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Item VAS details for Cloud Packing App'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_CLOUDPACKING_ITEM_VAS
  as select from I_SalesDocument         as SalesDocument
    inner join   I_SalesDocumentItem     as SalesDocumentItem on SalesDocumentItem.SalesDocument = SalesDocument.SalesDocument
    inner join   I_DeliveryDocumentItem as DeliveryDocumentItem on  SalesDocumentItem.SalesDocument     = DeliveryDocumentItem.ReferenceSDDocument
                                                                and SalesDocumentItem.SalesDocumentItem = DeliveryDocumentItem.ReferenceSDDocumentItem
    inner join   Z_I_ValAddedSrvcSDBasic as ValAddedSrvc      on  ValAddedSrvc.ValAddedSrvcTransactionNumber = SalesDocument.fsh_transaction
                                                              and ValAddedSrvc.ValAddedSrvcSDRefDocNmbr      = SalesDocumentItem.SalesDocument
                                                              and ValAddedSrvc.ValAddedSrvcSDRefDocItem      = SalesDocumentItem.SalesDocumentItem
    inner join   Z_I_ValAddedSubSrvc     as ValAddedSubSrvc   on ValAddedSubSrvc.ValueAddedSubServiceType = ValAddedSrvc.ValueAddedSubServiceType
{
  key SalesDocumentItem.SalesDocument,
  key SalesDocumentItem.SalesDocumentItem,
  key DeliveryDocumentItem.DeliveryDocument,
  key DeliveryDocumentItem.DeliveryDocumentItem,
      SalesDocument.fsh_transaction,
      ValAddedSubSrvc.ValueAddedServiceType    as VASServiceType,
      ValAddedSubSrvc.ValueAddedSubServiceType as VASSubServiceType,
      ValAddedSubSrvc.ValueAddedSubServiceDesc as VASSubServiceTypeDesc
}
where
      SalesDocument.fsh_transaction is not initial
  and SalesDocument.fsh_transaction is not null
