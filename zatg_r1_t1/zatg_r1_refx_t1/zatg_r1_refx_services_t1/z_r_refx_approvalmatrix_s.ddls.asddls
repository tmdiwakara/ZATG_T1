@EndUserText.label: 'Approval Matrix Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity Z_R_REFX_APPROVALMATRIX_S
  as select from    I_Language
    left outer join I_CstmBizConfignLastChgd on I_CstmBizConfignLastChgd.ViewEntityName = 'Z_I_REFX_APPROVALMATRIX'
  composition [0..*] of Z_I_REFX_APPROVALMATRIX as _ApprovalMatrix
{
  key 1                                            as SingletonID,
      _ApprovalMatrix,
      I_CstmBizConfignLastChgd.LastChangedDateTime as LastChangedAtMax,
      cast( '' as sxco_transport)                  as TransportRequestID,
      cast( 'X' as abap_boolean preserving type)   as HideTransport

}
where
  I_Language.Language = $session.system_language
