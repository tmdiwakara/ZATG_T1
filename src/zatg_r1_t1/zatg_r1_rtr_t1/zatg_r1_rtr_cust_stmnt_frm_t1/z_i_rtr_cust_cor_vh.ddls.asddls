/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_CUST_COR_VH------------------------------*
*CDS Description : Search Help for Correspondence Type-------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Zuber Khan (TM6533) 20250408--------DS4K901387--------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for Correspondence'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define view entity Z_I_RTR_CUST_COR_VH
  as select distinct from I_CorrespondenceType
    inner join            Z_I_CA_PARAMETER as Parameter on(
      Parameter.PropertyVal1 = I_CorrespondenceType.Correspondence
    )

  association [0..1] to I_CorrespondenceTypeText as _Text on  $projection.Correspondence = _Text.Correspondence
                                                          and _Text.Language             = $session.system_language
{
      @EndUserText.label: 'Correspondence'
  key I_CorrespondenceType.Correspondence,

      @EndUserText.label: 'Correspondence Description'
      _Text.CorrespondenceName
}
where
  Parameter.PropName1 = 'CORRESPONDENCE_TYPE'
