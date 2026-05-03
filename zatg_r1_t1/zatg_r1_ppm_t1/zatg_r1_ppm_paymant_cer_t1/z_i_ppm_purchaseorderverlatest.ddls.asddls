/*-----------------------------------------------------------*
*CDS : CDS view for Latest Purchase Order Version -----------*
*------------------------------------------------------------*
*CDS Name : Z_I_PPM_PurchaseOrderVerLatest ------------------*
*CDS Description :CDS view for Latest Purchase Order Version *
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Latest Purchase Order Version'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_PurchaseOrderVerLatest
  as select from Z_I_PurchaseOrderVersion
{
  PurchaseOrder,
  cast (max(Version) as revno) as LatestVersion
}
where
       PurchasingDocumentCatergory =  'F'
  and(
       Version                     <> '00000000'
    and Version                     <> ''
  )
group by
  PurchaseOrder
