@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage WF Trigger'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L

define view entity Z_I_PTP_DAMAGEWFTRIGGER
  as select from zptp_dmg_wf_trig
{
  key wf_type            as WFType,
  key damage_code        as DamageCode,
  key bwart              as MovementType,
  key werks              as Plant,
  key lgort              as StorageLocation,
      wf_user            as WFUser,
      responsible_person as ResponsiblePerson,
      createdby          as Createdby,
      createdat          as Createdat,
      lastchangedby      as Lastchangedby,
      lastchangedat      as Lastchangedat
}
