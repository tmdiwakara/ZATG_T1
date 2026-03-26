@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Add email addresses'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L

define view entity Z_I_PTP_WFDAMAGEVENDOREMAIL
  as select from zptp_wf_dmg_mail
  association     to parent Z_R_PTP_DAMAGEINCIDENTHEADER as _IncHDR on $projection.IncidentID = _IncHDR.IncidentID
  association [1] to Z_I_PTP_DAMAGEINCIDENTHEADER        as _Header on $projection.IncidentID = _Header.IncidentID
{
  key inc_id        as IncidentID,
  key email         as Email,
      vendor_name   as VendorName,
      inactive      as Inactive,
      _Header.IncidentStatus,
      _Header.RespPerson,
      @Semantics.user.createdBy: true
      createdby     as Createdby,
      @Semantics.systemDateTime.createdAt: true
      createdat     as Createdat,
      @Semantics.user.lastChangedBy: true
      lastchangedby as Lastchangedby,
      @Semantics.systemDateTime.lastChangedAt: true
      lastchangedat as Lastchangedat,

      _IncHDR
}
