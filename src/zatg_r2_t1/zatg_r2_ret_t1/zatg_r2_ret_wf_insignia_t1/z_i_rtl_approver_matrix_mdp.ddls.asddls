@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Approval Matrix for Markdown & Promotion'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_RTL_APPROVER_MATRIX_MDP
  as select from zrtl_event_appr
{
  key user_id       as UserId,
      level1_appr1  as Level1Approver1,
      level1_appr2  as Level1Approver2,
      level1_appr3  as Level1Approver3,
      level2_appr1  as Level2Approver1,
      level2_appr2  as Level2Approver2,
      level2_appr3  as Level2Approver3,
      createdby     as Createdby,
      createdat     as Createdat,
      lastchangedby as Lastchangedby,
      lastchangedat as Lastchangedat
}
