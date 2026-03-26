/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_ECOMDELIVERYTYPES   ---------------------------------*
*CDS Description : E-Com Delivery Order ---------------------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250227     | DS4K901108       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'E-Com Delivery Order'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #B,
    sizeCategory: #S,
    dataClass: #MASTER
}
define view entity Z_I_OTC_ECOMDELIVERYTYPES
  as select from Z_I_CA_PARAMETER
{
  PropertyVal1  as EComDeliveryType,
  PropertyDesc1 as Description
}
where
      RicefID    = 'OTC-OB-I0008'
  and ActionCode = 'ECOM_DELIVERY_TYPES'
  and PropName1  = 'DELIVERYDOCUMENTTYPE'
