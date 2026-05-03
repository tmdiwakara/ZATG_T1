@EndUserText.label: 'Jimmy Choo Supplier Table'
@AccessControl.authorizationCheck: #CHECK
define view entity Z_I_PTP_JCSUPPLIER
  as select from zptp_jimmy_supp
  association to parent Z_R_PTP_JCSUPPLIER_S as _JimmyChooSupplieAll on $projection.SingletonID = _JimmyChooSupplieAll.SingletonID
{
  key zjc_supplier    as ZjcSupplier,
      zjc_ekorg       as ZjcEkorg,
      werks           as Werks,
      created_by      as CreatedBy,
      created_at      as CreatedAt,
      last_changed_by as LastChangedBy,
      last_changed_at as LastChangedAt,
      1               as SingletonID,
      _JimmyChooSupplieAll

}
