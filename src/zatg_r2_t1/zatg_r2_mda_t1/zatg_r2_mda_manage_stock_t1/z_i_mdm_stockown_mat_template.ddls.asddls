@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Template Download Material'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDM_STOCKOWN_MAT_TEMPLATE
  as select from Z_R_MDM_STOCKOWN
{
  key cast ( '' as abap.char(40) ) as Material_Number,
      cast('' as abap.char(10) )   as creation_Date
}
