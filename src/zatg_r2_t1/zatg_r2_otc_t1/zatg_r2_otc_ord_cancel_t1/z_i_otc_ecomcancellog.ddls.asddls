@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.usageType:{
    serviceQuality: #B,
    sizeCategory: #L,
    dataClass: #TRANSACTIONAL
}
@EndUserText.label: 'E-Commerce Order Cancel LOG'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_OTC_ECOMCANCELLOG
  as select from zotc_ecomcanclog
{
  key log_id                as LogId,
  key cancel_reference      as CancelReference,
      severity              as Severity,
      case severity
      when 'E' then 'Error'
      when 'S' then 'Success'
      else ''
      end                   as SeverityLong,
      log_description       as LogDescription,
      created_by            as CreatedBy,
      created_date          as CreatedDate,
      last_changed_by       as LastChangedBy,
      last_changed_at       as LastChangedAt,
      local_last_changed_at as LocalLastChangedAt
}
