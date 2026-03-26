@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage WF Type'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L

define root view entity Z_R_PTP_DAMAGEWFTYPE
  as select from Z_I_PTP_DAMAGEWFTYPE
{
  key WFType,
      WFTypeDesc,
      Inactive,
      @Semantics.user.createdBy: true
      Createdby,
      CreatedbyName,
      @Semantics.systemDateTime.createdAt: true
      Createdat,
      @Semantics.user.lastChangedBy: true
      Lastchangedby,
      LastchangedbyName,
      @Semantics.systemDateTime.lastChangedAt: true
      Lastchangedat
}
