/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_SALESDOC_CACNEL_STATUS---------------------------------*
*CDS Description : Sales Document Overall Cancelled Status-----------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sales Document Overall Cancelled Status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_SALESDOC_CACNEL_STATUS
  as select from I_SalesDocumentItem    as SalesDocumentItem
    inner join   I_DeliveryDocumentItem as DeliveryDocumentItem on  SalesDocumentItem.SalesDocument     = DeliveryDocumentItem.ReferenceSDDocument
                                                                and SalesDocumentItem.SalesDocumentItem = DeliveryDocumentItem.ReferenceSDDocumentItem
{
  key SalesDocumentItem.SalesDocument,
  key DeliveryDocumentItem.DeliveryDocument,
      count( distinct case when SalesDocumentItem.SalesDocumentRjcnReason = '' then 1 end )  as NotRejectedCount,
      count( distinct case when SalesDocumentItem.SalesDocumentRjcnReason <> '' then 1 end ) as RejectedCount,
      case when count( distinct case when SalesDocumentItem.SalesDocumentRjcnReason = '' then 1 end ) = 0
           then 'X'
           else ''
      end                                                                                    as IsFullyRejected
}
group by
  SalesDocumentItem.SalesDocument,
  DeliveryDocumentItem.DeliveryDocument
