@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Custom CDS view for Table ZPTP_INC_HDR'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #L,
    dataClass: #TRANSACTIONAL
}
define view entity Z_I_PTP_DAMAGEINCIDENTHEADER
  as select from zptp_inc_hdr
{
  key inc_id             as IncidentID,
      inc_title          as IncidentTitle,
      inc_details        as IncidentDetails,
      inc_type           as IncidentType,
      inc_src            as IncidentSource,
      damage_code        as DamageCode,
      inc_priority       as Priority,
      inc_status         as IncidentStatus,
      bukrs              as CompanyCode,
      ekorg              as PurchaseOrg,
      ekgrp              as PurchasingGroup,
      werks              as Plant,
      lifnr              as Supplier,
      lgort              as Lgort,
      resolution         as Resolution,
      resp_team          as RespTeam,
      resp_person        as RespPerson,
      resp_person_status as RespPersonStatus,
      created_by         as CreatedBy,
      created_at         as CreatedAt,
      last_changed_by    as LastChangedBy,
      last_changed_at    as LastChangedAt
}
