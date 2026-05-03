@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: '##GENERATED ZWARRANTY_ITEM'
@ObjectModel.usageType:{dataClass: #TRANSACTIONAL,serviceQuality: #X,sizeCategory: #S}
define root view entity Z_R_OTC_WAR_CERT_ITEM
  as select from zwarranty_item as WarrantyItem
{
  key wcert_no              as WcertNo,
  key del_no                as DelNo,
  key item                  as Item,
  key version               as Version,
      del_item_no           as DelItemNo,
      warranty_type         as WarrantyType,
      warranty_months       as WarrantyMonths,
      warranty_sdate        as WarrantySdate,
      warranty_edate        as WarrantyEdate,
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      //@Semantics.systemDateTime.: true
      @Semantics.dateTime:true
      created_date          as CreatedDate,
      created_time          as CreatedTime,
      //@Semantics.user.lastChangedBy: true
      changed_by            as ChangedBy,
      changed_date          as ChangedDate,
      changed_time          as ChangedTime,
      @Semantics.user.localInstanceLastChangedBy: true
      last_changed_by       as LastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      last_changed_at       as LastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      local_last_changed_at as LocalLastChangedAt

}
