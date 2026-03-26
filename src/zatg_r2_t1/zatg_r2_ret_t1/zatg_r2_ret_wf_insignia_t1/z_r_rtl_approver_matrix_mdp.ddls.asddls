@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Approval Matrix for Markdown & Promotion'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_RTL_APPROVER_MATRIX_MDP
  as select from Z_I_RTL_APPROVER_MATRIX_MDP
  association [1..*] to Z_I_CA_USER as _User on _User.PersonFullName is not initial
{
  key UserId,
      _User[1:UserID=$projection.userid].PersonFullName          as UserName,
      Level1Approver1,
      _User[1:UserID=$projection.Level1Approver1].PersonFullName as Level1Approver1Name,
      Level1Approver2,
      _User[1:UserID=$projection.Level1Approver2].PersonFullName as Level1Approver2Name,
      Level1Approver3,
      _User[1:UserID=$projection.Level1Approver3].PersonFullName as Level1Approver3Name,
      Level2Approver1,
      _User[1:UserID=$projection.Level2Approver1].PersonFullName as Level2Approver1Name,
      Level2Approver2,
      _User[1:UserID=$projection.Level2Approver2].PersonFullName as Level2Approver2Name,
      Level2Approver3,
      _User[1:UserID=$projection.Level2Approver3].PersonFullName as Level2Approver3Name,
      @Semantics.user.createdBy: true
      Createdby,
      _User[1:UserID=$projection.Createdby].PersonFullName       as CreatedbyName,
      @Semantics.systemDateTime.createdAt: true
      Createdat,
      @Semantics.user.lastChangedBy: true
      Lastchangedby,
      _User[1:UserID=$projection.Lastchangedby].PersonFullName   as LastchangedbyName,
      @Semantics.systemDateTime.lastChangedAt: true
      Lastchangedat
}
