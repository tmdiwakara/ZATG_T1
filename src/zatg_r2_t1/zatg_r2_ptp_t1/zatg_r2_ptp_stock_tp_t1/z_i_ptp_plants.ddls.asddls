@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Plant Array based on Material'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_PLANTS
  as select distinct from Z_I_PTP_MARC_EXT as MaterialPlant
    inner join            I_Plant      as _Plant on(
      _Plant.Plant = MaterialPlant.Werks
    )
{
  key MaterialPlant.Matnr,
      _Plant.Plant

}
where
  _Plant.PlantCategory = 'A'
