@EndUserText.label: 'PPM Payment Certificate Status'
@AccessControl.authorizationCheck: #CHECK
define view entity Z_I_PPM_PaymentCert
  as select from zppm_pcstatus
  association to parent Z_I_PPM_PaymentCert_S as _PpmPaymentCertifAll on $projection.SingletonID = _PpmPaymentCertifAll.SingletonID
{
  key pc_status             as PcStatus,
      descr                 as Descr,
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      last_changed_by       as LastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      last_changed_at       as LastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      1                     as SingletonID,
      _PpmPaymentCertifAll

}
