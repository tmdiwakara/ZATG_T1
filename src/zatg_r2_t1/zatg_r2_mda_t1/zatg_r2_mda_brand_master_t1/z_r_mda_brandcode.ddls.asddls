@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS For Brand Code'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
serviceQuality: #A,
      sizeCategory : #M,
      dataClass: #CUSTOMIZING}
define root view entity Z_R_MDA_BrandCode
  as select from I_Brand

{
  key Brand                                                as BrandCode,
   key cast('' as abap.char( 4 ))                           as ChangeType,
  key _Text[1:Language=$session.system_language].BrandName as BrandDesc,
  key cast('' as abap.char( 220 )) as Status,
  key cast('' as abap.char( 3 )) as StatusId
}
