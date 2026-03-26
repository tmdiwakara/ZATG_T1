@EndUserText.label: 'Parameters for Document Status Update'
@AccessControl.authorizationCheck: #CHECK
define view entity Z_I_OTC_DOCSTPARA
  as select from zotc_doc_st_para
  association to parent Z_R_OTC_DOCSTPARA_S as _ParametersForDocAll on $projection.SingletonID = _ParametersForDocAll.SingletonID
{
  key bound_app       as BoundApp,
  key doc_category    as DocCategory,
  key status          as Status,
  key param           as Param,
  key seq_no          as SeqNo,
      value           as Value,
      @Semantics.user.createdBy: true
      created_by      as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at      as CreatedAt,
      @Semantics.user.lastChangedBy: true
      last_changed_by as LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at as LastChangedAt,
      1               as SingletonID,
      _ParametersForDocAll

}
