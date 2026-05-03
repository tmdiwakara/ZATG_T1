@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'enhancement framework header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_R_ENH_HEADER
  as select from zca_enh_header
  composition [0..*] of Z_I_ENH_DETAIL as _EnhDetail
  association [0..*] to Z_I_CA_USER    as _User on _User.PersonFullName is not initial
{
  key enhid                                                    as EnhID,
      enhdes                                                   as EnhDesc,
      classname                                                as ClassName,
      methodname                                               as MethodName,
      enhspotname                                              as EnhSpotName,
      zexit                                                    as ZExit,
      enhbadiid                                                as EnhBadiID,
      bte_event                                                as BteEvent,
      active                                                   as Active,

      @Semantics.user.createdBy: true
      created_by                                               as CreatedBy,
      _User[1:UserID=$projection.CreatedBy].PersonFullName     as CreatedByName,
      @Semantics.systemDateTime.createdAt: true
      created_at                                               as CreatedAt,
      @Semantics.user.lastChangedBy: true
      last_changed_by                                          as LastChangedBy,
      _User[1:UserID=$projection.LastChangedBy].PersonFullName as LastChangedByName,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at                                          as LastChangedAt,

      _EnhDetail
}
