@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Workflow Type'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L

define view entity Z_I_PTP_DAMAGEWFTYPE
  as select from zptp_dmg_wftype
  association [0..*] to Z_CA_I_USERVH as _User on _User.PersonFullName is not initial
{
  key wf_type                                                  as WFType,
      wf_type_desc                                             as WFTypeDesc,
      inactive                                                 as Inactive,
      createdby                                                as Createdby,
      _User[1:UserID=$projection.Createdby].PersonFullName     as CreatedbyName,
      createdat                                                as Createdat,
      lastchangedby                                            as Lastchangedby,
      _User[1:UserID=$projection.Lastchangedby].PersonFullName as LastchangedbyName,
      lastchangedat                                            as Lastchangedat
}
