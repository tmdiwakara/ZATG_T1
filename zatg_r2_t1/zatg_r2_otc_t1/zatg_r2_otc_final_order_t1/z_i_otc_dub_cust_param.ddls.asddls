/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_DUB_CUST_PARAM                      -----------------*
*CDS Description : Final Order Event filter param Baisc View ------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250317     | DS4K901108       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Final Order Event filter param'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #B,
    sizeCategory: #S,
    dataClass: #MASTER
}
define view entity Z_I_OTC_DUB_CUST_PARAM
  as select from Z_I_CA_PARAMETER as _Main
{
  key      RicefID,
  key      PropSeq,
           ActionCode,

           cast(PropertyVal1 as auart) as SalesOrderType,
           cast(PropertyVal2 as vkorg) as SalesOrganization,
           cast(PropertyVal3 as lfart) as DeliveryType
}
where
      _Main.RicefID    = 'OTC-OB-I0008'
  and _Main.ActionCode = 'SYNC'
