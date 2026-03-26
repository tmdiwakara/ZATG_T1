@EndUserText.label: 'Value Help for Warranty Type'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
serviceQuality: #A,
      sizeCategory : #S,
      dataClass: #MASTER}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity Z_I_OTC_Wcert_WTypeVH as select from zca_parameter
{
    @Consumption.filter.hidden: true
    //@UI.hidden: true
    @EndUserText.label: 'Warranty Type'
    @ObjectModel.text.element: [ 'WtypeName' ]
    key prop_seq as Wtype,
    @Consumption.filter.hidden: true
    @EndUserText.label: 'Warranty Type'
    key property_val1 as WtypeName
}

where ricef_id = 'OTC-F0009' and action_code = 'VALUEHELP' and prop_name1 = 'IWARRANTYTYPE'
