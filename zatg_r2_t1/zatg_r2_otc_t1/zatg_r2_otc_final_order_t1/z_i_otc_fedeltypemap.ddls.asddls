@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FAREYE related Delivery Type mapping'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_FEDELTYPEMAP
  as select from Z_I_CA_MAPPING
{
  key  Boundaryappkey1                             as Boundaryappkey1,
       Boundaryappvalue1                           as Boundaryappvalue1,
       ltrim(cast( Sapvalue1 as abap.char(2)),'0') as DeliveryPriority,
       Boundaryappkey2                             as BOUNDARYAPPKEY2,
       Boundaryappvalue2                           as BOUNDARYAPPVALUE2,
       Sapkey2                                     as SAPKEY2,
       Sapvalue2                                   as SAPVALUE2,
       Boundaryappkey3                             as BOUNDARYAPPKEY3,
       Boundaryappvalue3                           as BOUNDARYAPPVALUE3

}
where
      Boundaryapp    = 'FAREYE'
  and Businessobject = 'DELIVERYPRIORITY'
