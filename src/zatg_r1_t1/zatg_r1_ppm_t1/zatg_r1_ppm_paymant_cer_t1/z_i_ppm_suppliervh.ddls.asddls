/*-----------------------------------------------------------*
*CDS : VH for Project Definition ----------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_PPM_SupplierVH -----------=------------------*
*CDS Description :VH for Project Definition -----------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@EndUserText.label: 'VH for Project Definition'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_SupplierVH as select distinct from Z_R_PPM_ProjectPOItem
{
    @Consumption.filter.hidden: true
    key Supplier,
    @Consumption.filter.hidden: true
    SupplierName
}
