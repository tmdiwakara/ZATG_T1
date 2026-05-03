/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_SHIPMENTEXIT                -------------------------*
*CDS Description : Shipment Exit Basic View     -------------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Deepthi G (TM6701)   |  20250716     | DS4K902880                     --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Shipment Exit'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_SHIPMENTEXIT
  as select distinct from Z_I_OTC_EXITCONF_API_IB as _exitconf
  association [1..1] to Z_I_DECLARE_INF      as _declare  on _exitconf.DeliveryNo = _declare.Delivery
//  association [1..1] to Z_I_OTC_DCBC_CODES as _dcbccode on _exitconf.courierbp = _dcbccode.Lfart
  association [1..1] to Z_I_DELIVERY_DCBC_BPCODE as _dcbccode on _exitconf.DeliveryNo = _dcbccode.DeliveryDocument
{
  key _exitconf.transportDocNo,
      _exitconf.DeliveryNo,  
      _exitconf.AirWaybillNo,
      _exitconf.ActualDepartureDate,
      _exitconf.ActualDepartureTime,
      _exitconf.CarrierNumber,
      _exitconf.PointOfExit,
      _declare.DeclareNo,
      _declare,
      1                     as claimSubmissionParty,
      _dcbccode.BrokBscode    as claimSubPartyBusCode,
      _dcbccode.DebitCredit as debitCreditAccountNo

}
