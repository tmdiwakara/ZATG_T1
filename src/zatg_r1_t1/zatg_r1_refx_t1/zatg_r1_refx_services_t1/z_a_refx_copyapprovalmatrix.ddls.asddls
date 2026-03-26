@EndUserText.label: 'Copy Approval Matrix'
define abstract entity Z_A_REFX_COPYAPPROVALMATRIX
{
  @EndUserText.label: 'New Company Code'
  Bukrs        : bukrs;
  @EndUserText.label: 'New Contract Type'
  ContractType : recncontracttype;
  @EndUserText.label: 'New Condition Type'
  Condtype     : recdcondtype;
  @EndUserText.label: 'New Approver Level'
  ApprLevel    : zre_aprlvl;

}
