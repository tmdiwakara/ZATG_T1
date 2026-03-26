/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_CLOUDPACKING_ORDERVAT----------------------------------*
*CDS Description : Order VAT for Cloud Packing App-------------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Order VAT for Cloud Packing App'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_CLOUDPACKING_ORDERVAT
  as select from I_SalesDocumentItem    as SalesDocumentItem
    inner join   I_DeliveryDocumentItem as DeliveryDocumentItem on  SalesDocumentItem.SalesDocument     = DeliveryDocumentItem.ReferenceSDDocument
                                                                and SalesDocumentItem.SalesDocumentItem = DeliveryDocumentItem.ReferenceSDDocumentItem
    inner join   I_SalesDocument        as SalesDocument        on SalesDocument.SalesDocument = SalesDocumentItem.SalesDocument
    inner join   Z_I_PRICINGELEMENT_T2  as _PricingElement      on  _PricingElement.PricingDocument     = SalesDocument.SalesDocumentCondition
                                                                and _PricingElement.PricingDocumentItem = SalesDocumentItem.SalesDocumentItem
                                                                and (
                                                                   _PricingElement.ConditionType        = 'MSWT'
                                                                   or _PricingElement.ConditionType     = 'MSWI'
                                                                 )
{
  key SalesDocumentItem.SalesDocument,
  key DeliveryDocumentItem.DeliveryDocument,
  key _PricingElement.ConditionType,
      sum(_PricingElement.ConditionRateValue) as TotalConditionRateValue
}
group by
  SalesDocumentItem.SalesDocument,
  DeliveryDocumentItem.DeliveryDocument,
  _PricingElement.ConditionType
