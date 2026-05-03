@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Ecom Cabcellation Log'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #L,
    dataClass: #TRANSACTIONAL
}
define view entity Z_C_OTC_ECOM_CANC_LOG as select from zotc_ecomcanclog
{
    key log_id as LogID,
    cancel_reference as CancelReference,
    severity as Severity,
    log_description as LogDescription,
    created_by as CreatedBy,
    created_date as CreatedDate,
    last_changed_by as LastChangedBy,
    last_changed_at as LastChangedAt,
    local_last_changed_at as LocalLastChangedAt
}
