@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for flag fields'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_DIGI_FLAGVH
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T( p_domain_name: 'ZOTC_DO_DIGI_FLAG' )
{
  key domain_name,
  key value_position,
      @Semantics.text: true
  key value_low as Value,
      @Semantics.language: true
  key language,
      text
}
where
  language = $session.system_language
