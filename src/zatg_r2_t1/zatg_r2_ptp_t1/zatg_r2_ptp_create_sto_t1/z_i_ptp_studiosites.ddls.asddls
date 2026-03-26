@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Studio Sites'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_StudioSites
  as select from zptp_param_sites
{
  key purch_org             as PurchasingOrganization,
  key store_loc_id          as StoreLocationID,
//  key case
//    when zptp_param_sites.studio_loc_id is not initial
//      and zptp_param_sites.studio_loc_id <> ''
//      and length(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(zptp_param_sites.studio_loc_id, '0', ''), '1', ''), '2', ''), '3', ''), '4', ''), '5', ''), '6', ''), '7', ''), '8', ''), '9', '')) = 0
//    then lpad(zptp_param_sites.studio_loc_id, 10, '0')
//    else zptp_param_sites.studio_loc_id
//  end as StudioLocationID
 key studio_loc_id          as StudioLocationID
}
