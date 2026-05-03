@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for HTS Codes'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDA_HTSCodeVH as select from Z_R_MDA_HTSCODES
{
    @EndUserText.label: 'HTS Code'
    key HTSCode,
    @EndUserText.label: 'HTS Description'
    HTSDesc,
    @EndUserText.label: 'Created Date'
    CreatedAt,
    @EndUserText.label: 'Updated Date'
    UpdatedAt
}
