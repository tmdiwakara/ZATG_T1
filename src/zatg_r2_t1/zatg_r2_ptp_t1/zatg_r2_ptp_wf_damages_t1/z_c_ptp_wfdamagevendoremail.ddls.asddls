@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage Incident Email'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #S

define view entity Z_C_PTP_WFDAMAGEVENDOREMAIL
  as projection on Z_I_PTP_WFDAMAGEVENDOREMAIL
{
  key IncidentID,
  key Email,
      VendorName,
      Inactive,
      Createdby,
      Createdat,
      Lastchangedby,
      Lastchangedat,

      _IncHDR : redirected to parent Z_C_PTP_DAMAGEINCIDENTHEADER
}
