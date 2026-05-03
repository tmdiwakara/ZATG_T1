@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Deliver Document'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{dataClass: #MASTER,serviceQuality: #X,sizeCategory: #S}
@ObjectModel.semanticKey: ['WcertNo' ]
@UI.presentationVariant: [
  { qualifier: 'xxx',
    requestAtLeast: [
      'WcertNo'
    ],
    sortOrder: [
      {
        by: 'WcertNo',
        direction: #ASC
      }
    ],
    visualizations: [{type: #AS_LINEITEM }]
  }
]
define view entity Z_I_OTC_WCERT_WCERTNOVH
  as select distinct from Z_R_OTC_WAR_CERT_HEAD as HEAD 
{         
 @Consumption.filter.hidden: true
//  @Consumption.filter.multipleSelections: true
  @EndUserText.label: 'Wcert No'
  key HEAD.WcertNo as WcertNo,
  @EndUserText.label: 'Delivery Document'
  //@Consumption.filter.hidden: true
  key HEAD.DelNo as DelNo

}
