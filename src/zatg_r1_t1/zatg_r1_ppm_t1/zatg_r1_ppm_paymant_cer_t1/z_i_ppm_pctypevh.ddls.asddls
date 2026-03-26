/*-----------------------------------------------------------*
*CDS : VH for PC Type ---------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_PPM_PCTypeVH ------------------------------*
*CDS Description : VH for PC Type ---------------------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH for PC Type'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity Z_I_PPM_PCTypeVH as select from Z_R_PPM_PCTYPE
{
    @ObjectModel.text.element: [ 'Descr' ]
    key PcType as PCType,
    Descr
}
