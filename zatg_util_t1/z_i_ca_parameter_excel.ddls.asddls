@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Parameter Table Excel Download'
@Metadata.ignorePropagatedAnnotations: false
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_CA_PARAMETER_EXCEL
  as select from Z_R_CA_PARAMETER
{
      @EndUserText.label: 'RICEF ID'
  key RicefID,
      @EndUserText.label: 'Actn. Code'
  key ActionCode,
      @EndUserText.label: 'Sequence Number'
  key PropSeq,
      @EndUserText.label: 'Prop. Name 1'
      PropName1,
      @EndUserText.label: 'Prop. Value 1'
      PropertyVal1,
      @EndUserText.label: 'Prop. Description 1'
      PropertyDesc1,
      @EndUserText.label: 'Prop. Name 2'
      PropName2,
      @EndUserText.label: 'Prop. Value 2'
      PropertyVal2,
      @EndUserText.label: 'Prop. Description 2'
      PropertyDesc2,
      @EndUserText.label: 'Prop. Name 3'
      PropName3,
      @EndUserText.label: 'Prop. Value 3'
      PropertyVal3,
      @EndUserText.label: 'Prop. Description 3'
      PropertyDesc3,
      @EndUserText.label: 'Prop. Name 4'
      PropName4,
      @EndUserText.label: 'Prop. Value 4'
      PropertyVal4,
      @EndUserText.label: 'Prop. Description 4'
      PropertyDesc4,
      @EndUserText.label: 'Prop. Name 5'
      PropName5,
      @EndUserText.label: 'Prop. Value 5'
      PropertyVal5,
      @EndUserText.label: 'Prop. Description 5'
      PropertyDesc5,
      @EndUserText.label: 'Prop. Data'
      PropertyData,
      @EndUserText.label: 'Comment'
      ParaComment,
      @EndUserText.label: 'Owner'
      Owner
}
