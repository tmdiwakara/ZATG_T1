@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for Jimmy mandatory fields'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDA_JIMMY_MFLD as select from ztmda_jimmy_mfld
{
    key zfld_name as FieldName,
    zmandatory as Mandatory,
    zlabel     as LabelID
}
