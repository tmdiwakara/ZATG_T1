/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_CLOUDPACKING_SOITEM------------------------------------*
*CDS Description : Header details from Sales Doc Item for Cloud Packing App*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Header details from Sales Doc Item for Cloud Packing App'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_CLOUDPACKING_SOITEM
  as select from I_SalesDocumentItem    as SalesDocumentItem
    inner join   I_DeliveryDocumentItem as DeliveryDocumentItem on  SalesDocumentItem.SalesDocument     = DeliveryDocumentItem.ReferenceSDDocument
                                                                and SalesDocumentItem.SalesDocumentItem = DeliveryDocumentItem.ReferenceSDDocumentItem
{
  key SalesDocumentItem.SalesDocument,
  key DeliveryDocumentItem.DeliveryDocument,
      max(SalesDocumentItem.ZZ1_DIGILOC_SDI)        as ZZ1_DIGILOC_SDI,
      max(SalesDocumentItem.ZZ1_CUSTOMER_GROUP_SDI) as ZZ1_CUSTOMER_GROUP_SDI
}
group by
  SalesDocumentItem.SalesDocument,
  DeliveryDocumentItem.DeliveryDocument
