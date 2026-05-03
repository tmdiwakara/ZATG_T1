/*-----------------------------------------------------------*
*CDS : VH for PC Status -------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_PPM_PCSTATUSVH ------------------------------*
*CDS Description : VH for PC Status -------------------------*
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
define view entity Z_I_PPM_PCSTATUSVH as select from Z_R_PPM_PCSTATUS
{
    @Consumption.filter.hidden: true
    @ObjectModel.text.element: [ 'Descr' ]
    key PcStatus as PCStatus,
    @Consumption.filter.hidden: true
    @Semantics.text: true
    Descr
}
//where PcStatus <>  '1'
