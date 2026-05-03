@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH for Supplier Plant'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_SupplierPlantVH as select distinct from Z_I_PTP_StudioSites  
inner join I_Plant
    on I_Plant.Plant = Z_I_PTP_StudioSites.StoreLocationID
{
    key I_Plant.Plant,
        I_Plant.PlantName
}
