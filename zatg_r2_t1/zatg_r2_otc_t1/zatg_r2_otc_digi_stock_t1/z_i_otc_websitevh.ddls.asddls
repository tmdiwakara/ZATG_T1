@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Website value help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_WEBSITEVH
  as select from zca_parameter
{
      //    key ricef_id as RicefId,
      //    key action_code as ActionCode,
      //    key prop_seq as PropSeq,
      //    prop_name1 as PropName1,
  key property_val1 as Website
      //    property_desc1 as PropertyDesc1,
      //    prop_name2 as PropName2,
      //    property_val2 as PropertyVal2,
      //    property_desc2 as PropertyDesc2,
      //    prop_name3 as PropName3,
      //    property_val3 as PropertyVal3,
      //    property_desc3 as PropertyDesc3,
      //    prop_name4 as PropName4,
      //    property_val4 as PropertyVal4,
      //    property_desc4 as PropertyDesc4,
      //    prop_name5 as PropName5,
      //    property_val5 as PropertyVal5,
      //    property_desc5 as PropertyDesc5,
      //    property_data as PropertyData,
      //    para_comment as ParaComment,
      //    owner as Owner,
      //    created_by as CreatedBy,
      //    created_at as CreatedAt,
      //    last_changed_by as LastChangedBy,
      //    last_changed_at as LastChangedAt
}
where
      ricef_id    = 'OTC-E0030'
  and action_code = 'DIGITAL_PLATFORM'
  and prop_name1  = 'WEBSITE'
