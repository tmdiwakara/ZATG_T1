@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'enhancement framework detail'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #S,
    dataClass: #MASTER
}
define view entity Z_I_ENH_DETAIL
  as select from zca_enh_detail
  association to parent Z_R_ENH_HEADER as _EnhHeader on $projection.EnhID = _EnhHeader.EnhID
{
  key enhid           as EnhID,
  key seqno           as SeqNo,
      flt1            as Flt1,
      fltv1           as FltV1,
      flt2            as Flt2,
      fltv2           as FltV2,
      flt3            as Flt3,
      fltv3           as FltV3,
      flt4            as Flt4,
      fltv4           as FltV4,
      flt5            as Flt5,
      fltv5           as FltV5,
      active          as Active,
      @Semantics.user.createdBy: true
      created_by      as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at      as CreatedAt,
      @Semantics.user.lastChangedBy: true
      last_changed_by as LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at as LastChangedAt,

      _EnhHeader
}
