@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MDG CR Mandatory Check CDS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDA_MDGCRMandtField as select from ztmda_cr_mfld
{
    key model as Model,
    key crtype as Crtype,
    key entity as Entity,
    key field as Field,
    field_desc as FieldDesc,
    crstep as Crstep,
    createdby as Createdby,
    createdat as Createdat,
    lastchangedby as Lastchangedby,
    lastchangedat as Lastchangedat,
    locallastchangedat as Locallastchangedat
}
