@EndUserText.label: 'Maintain Approval Matrix Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_REFX_APPROVALMATRIX_S
  provider contract transactional_query
  as projection on Z_R_REFX_APPROVALMATRIX_S
{
  key SingletonID,
      LastChangedAtMax,
      TransportRequestID,
      HideTransport,
      _ApprovalMatrix : redirected to composition child Z_C_REFX_APPROVALMATRIX

}
