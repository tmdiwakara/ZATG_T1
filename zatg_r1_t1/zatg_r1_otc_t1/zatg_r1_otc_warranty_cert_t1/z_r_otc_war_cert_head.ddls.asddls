@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: '##GENERATED ZWARRANTY_HEADER'
@ObjectModel.usageType:{dataClass: #TRANSACTIONAL,serviceQuality: #X,sizeCategory: #S}
define root view entity Z_R_OTC_WAR_CERT_HEAD
  as select from zwarranty_header as WarrantyHeader
{
  key wcert_no as WcertNo,
  key del_no as DelNo,
  key version as Version,
  wcert_date as WcertDate,
  project_name as ProjectName,
  location as Location,
  consultant as Consultant,
  main_contract as MainContract,
  sub_contract as SubContract,
  our_ref as OurRef,
  req_text as RequiredText,
  add_text as AdditionalText,
  @Semantics.user.createdBy: true
  created_by as CreatedBy,
  //@Semantics.systemDateTime.createdAt: true
  @Semantics.businessDate.at:true
  created_date as CreatedDate,
  created_time as CreatedTime,
  @Semantics.user.lastChangedBy: true
  changed_by as ChangedBy,
  changed_date as ChangedDate,
  changed_time as ChangedTime,
  @Semantics.user.localInstanceLastChangedBy: true
  last_changed_by as LastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  last_changed_at as LastChangedAt,
  @Semantics.systemDateTime.lastChangedAt: true
  local_last_changed_at as LocalLastChangedAt
  
}
