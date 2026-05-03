@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage WF Resolutions'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L

define view entity Z_I_PTP_DAMAGEWFRESOLUTION
  as select from zptp_wf_dmg_resl
{
  key resolution      as Resolution,
      resolution_desc as ResolutionDesc,
      inactive        as Inactive,
      createdby       as Createdby,
      createdat       as Createdat,
      lastchangedby   as Lastchangedby,
      lastchangedat   as Lastchangedat
}
