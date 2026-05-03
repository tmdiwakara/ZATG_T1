@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Event Types'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_RET_EVENTTYPE
  as select from zrtl_event_type
{
  key eventtype   as EventType,
      description as Description,
      application as Application
}
