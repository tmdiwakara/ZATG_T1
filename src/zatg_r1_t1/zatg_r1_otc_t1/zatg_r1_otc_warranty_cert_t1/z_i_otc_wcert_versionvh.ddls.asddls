@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Version'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{dataClass: #MASTER,serviceQuality: #X,sizeCategory: #S}
@UI.presentationVariant: [
  {
    requestAtLeast: [
      'Version'
    ],
    sortOrder: [
      {
        by: 'Version',
        direction: #DESC
      }
    ],
    visualizations: [{type: #AS_LINEITEM }]
  }
]
define view entity Z_I_OTC_Wcert_VersionVH as select distinct from Z_R_OTC_WAR_CERT_HEAD
{
    @Consumption.filter.hidden: true
    @EndUserText.label: 'Version'
    key Version,
    @Consumption.filter.hidden: true
    @EndUserText.label: 'WcertNo'
    key WcertNo,
    @Consumption.filter.hidden: true
    @EndUserText.label: 'DelNo'
    DelNo
}
