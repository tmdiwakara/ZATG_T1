@EndUserText.label: 'Jimmy Choo Supplier Table Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity Z_R_PTP_JCSUPPLIER_S
  as select from I_Language
    left outer join I_CstmBizConfignLastChgd on I_CstmBizConfignLastChgd.ViewEntityName = 'Z_I_PTP_JCSUPPLIER'
  composition [0..*] of Z_I_PTP_JCSUPPLIER as _JimmyChooSupplierTa
{
  key 1 as SingletonID,
  _JimmyChooSupplierTa,
  I_CstmBizConfignLastChgd.LastChangedDateTime as LastChangedAtMax,
  cast( '' as SXCO_TRANSPORT) as TransportRequestID,
  cast( 'X' as ABAP_BOOLEAN preserving type) as HideTransport
  
}
where I_Language.Language = $session.system_language
