@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Parameter table basic interface view'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #L,
    dataClass: #TRANSACTIONAL
}
define view entity Z_I_CA_PARAMETER
  as select from zca_parameter
{
  key ricef_id        as RicefID,
  key action_code     as ActionCode,
  key prop_seq        as PropSeq,
      @EndUserText.label: 'Prop. Name 1'
      prop_name1      as PropName1,
      @EndUserText.label: 'Prop. Value 1'
      property_val1   as PropertyVal1,
      @EndUserText.label: 'Prop. Description 1'
      property_desc1  as PropertyDesc1,
      @EndUserText.label: 'Prop. Name 2'
      prop_name2      as PropName2,
      @EndUserText.label: 'Prop. Value 2'
      property_val2   as PropertyVal2,
      @EndUserText.label: 'Prop. Description 2'
      property_desc2  as PropertyDesc2,
      @EndUserText.label: 'Prop. Name 3'
      prop_name3      as PropName3,
      @EndUserText.label: 'Prop. Value 3'
      property_val3   as PropertyVal3,
      @EndUserText.label: 'Prop. Description 3'
      property_desc3  as PropertyDesc3,
      @EndUserText.label: 'Prop. Name 4'
      prop_name4      as PropName4,
      @EndUserText.label: 'Prop. Value 4'
      property_val4   as PropertyVal4,
      @EndUserText.label: 'Prop. Description 4'
      property_desc4  as PropertyDesc4,
      @EndUserText.label: 'Prop. Name 5'
      prop_name5      as PropName5,
      @EndUserText.label: 'Prop. Value 5'
      property_val5   as PropertyVal5,
      @EndUserText.label: 'Prop. Description 5'
      property_desc5  as PropertyDesc5,
      property_data   as PropertyData,
      para_comment    as ParaComment,
      owner           as Owner,
      created_by      as CreatedBy,
      created_at      as CreatedAt,
      last_changed_by as LastChangedBy,
      last_changed_at as LastChangedAt
}
