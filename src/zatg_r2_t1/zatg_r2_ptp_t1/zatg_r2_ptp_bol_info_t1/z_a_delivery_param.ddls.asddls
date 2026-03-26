/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_A_DELIVERY_PARAM-------------------------------*
*CDS Description : Abstract view ------------------- --------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Asiri M (TM6535)  |  20250801  | DS4K903121      -----------*
*Description : Used to pass values to event as filters-------*
*------------------------------------------------------------*/
@EndUserText.label: 'Parameter for pass from Event Mesh'
define abstract entity Z_A_DELIVERY_PARAM
{
  @Event.context.attribute: 'xsaptype'
  DeliveryDocumentType : lfart;
  @Event.context.attribute: 'xsapplant'
  ShippingPoint       : werks_d;

}
