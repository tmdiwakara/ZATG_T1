/*-----------------------------------------------------------*
*CDS : VH for Project Definition ----------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_PPM_ProjectDefinitionVH ---------------------*
*CDS Description : VH for Project Definition ----------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@EndUserText.label: 'VH for Project Definition'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #B,
    sizeCategory: #XL,
    dataClass: #MASTER
}

@Search.searchable: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
define view entity Z_I_PPM_ProjectDefinitionVH
  as select distinct from Z_I_ProjectBasicData

{
      //@Consumption.filter.hidden: true
      @ObjectModel.text.element: [ 'ProjectDescription' ]
      @Search:{
        defaultSearchElement: true,
        fuzzinessThreshold: 0.8,
        ranking: #HIGH
      }
  key ProjectExternalID as Project,
      @Consumption.filter.hidden: true
      ProjectDescription

}
