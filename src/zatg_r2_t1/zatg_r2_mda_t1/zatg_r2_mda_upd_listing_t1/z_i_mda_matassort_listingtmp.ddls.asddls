@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Listing Template Download'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDA_matassort_LISTINGTMP 
as select from Z_R_MDA_MATERIAL_ASSORTMENT
{
    key Material,
    key Assortment,
    key TypeOfListing as Type_Of_Listing
}
