@AbapCatalog.sqlViewName: 'ZJCSUPP'
@AbapCatalog.compiler.compareFilter: true
//@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Jimmy Choo Supplier Site Data'
@Metadata.ignorePropagatedAnnotations: true
define view Z_I_PTP_JIMMY_SUPP
  as select from zptp_jimmy_supp
{
  key zjc_supplier as SupplierSite,
      zjc_ekorg    as PurchaseOrganization,
      werks        as Plant
}
