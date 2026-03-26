@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Approval Matrix for Markdown & Promotion'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_RTL_APPROVER_MATRIX_MDP
  provider contract transactional_query
  as projection on Z_R_RTL_APPROVER_MATRIX_MDP
{
      @ObjectModel.text.element: [ 'UserName' ]
  key UserId,
      UserName,
      @ObjectModel.text.element: [ 'Level1Approver1Name' ]
      Level1Approver1,
      Level1Approver1Name,
      @ObjectModel.text.element: [ 'Level1Approver2Name' ]
      Level1Approver2,
      Level1Approver2Name,
      @ObjectModel.text.element: [ 'Level1Approver3Name' ]
      Level1Approver3,
      Level1Approver3Name,
      @ObjectModel.text.element: [ 'Level2Approver1Name' ]
      Level2Approver1,
      Level2Approver1Name,
      @ObjectModel.text.element: [ 'Level2Approver2Name' ]
      Level2Approver2,
      Level2Approver2Name,
      @ObjectModel.text.element: [ 'Level2Approver3Name' ]
      Level2Approver3,
      Level2Approver3Name,
      @ObjectModel.text.element: [ 'CreatedbyName' ]
      Createdby,
      CreatedbyName,
      Createdat,
      @ObjectModel.text.element: [ 'LastchangedbyName' ]
      Lastchangedby,
      LastchangedbyName,
      Lastchangedat
}
