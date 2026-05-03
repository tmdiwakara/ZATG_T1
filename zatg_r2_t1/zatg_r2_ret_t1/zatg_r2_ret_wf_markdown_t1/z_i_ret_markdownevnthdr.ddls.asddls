@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Markdown Event Header'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_RET_MARKDOWNEVNTHDR
  as select from zrtl_event_hdr
  association [0..*] to Z_I_CA_USER       as _User      on _User.PersonFullName is not initial
  association [1]    to Z_I_RET_EVENTTYPE as _EventType on $projection.EventType = _EventType.EventType
{
  key event_id                                              as EventID,
  key version_id                                            as VersionID,
      event_type                                            as EventType,
      _EventType.Description                                as EventTypeDescription,
      function                                              as Function,
      description                                           as Description,
      start_date                                            as StartDate,
      start_time                                            as StartTime,
      end_date                                              as EndDate,
      end_time                                              as EndTime,
      status_code                                           as StatusCode,
      status_date                                           as StatusDate,
      promo_id                                              as PromotionID,
      zloc_hier_id                                          as LocationHierarchyID,
      approver_1                                            as Approver1,
      approver_2                                            as Approver2,
      appr1_dt                                              as L1ApproverDate,
      appr2_dt                                              as L2ApproverDate,
      create_date                                           as CreatedDate,
      change_date                                           as ChangedDate,
      create_by                                             as CreatedBy,
      _User[1: UserID=$projection.createdby].PersonFullName as CreatedByName,
      changed_by                                            as ChangedBy,
      _User[1: UserID=$projection.ChangedBy].PersonFullName as ChangedByName

}
