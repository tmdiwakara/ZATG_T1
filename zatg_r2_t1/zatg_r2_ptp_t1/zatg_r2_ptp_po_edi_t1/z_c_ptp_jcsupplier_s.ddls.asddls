@EndUserText.label: 'Maintain Jimmy Choo Supplier Table Singl'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_PTP_JCSUPPLIER_S
  provider contract transactional_query
  as projection on Z_R_PTP_JCSUPPLIER_S
{
  key SingletonID,
      LastChangedAtMax,
      TransportRequestID,
      HideTransport,
      _JimmyChooSupplierTa : redirected to composition child Z_C_PTP_JCSUPPLIER

}
