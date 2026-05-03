/*-----------------------------------------------------------------------------------------*
*                       CDS-View Change Tracking                                           *
*------------------------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_PO_SA_PARAM    --------------------------------------------------------*
*CDS Description : Abstract view for PO SA(Used to pass values to event as filters)--------*
*------------------------------------------------------------------------------------------*
*Created/Changed by        | ----Date------| Change#/Transport-----------------------------*
*Madhavi Kuruppu(TM6383)   |  20250827     | DS4K903899      ------------------------------*
*Description : Initial Development --------------------------------------------------------*
*------------------------------------------------------------------------------------------*/
@EndUserText.label: 'PO SA event payload'
define abstract entity Z_A_PTP_PO_SA_PARAM
{
  @Event.context.attribute: 'xsapplant'
  Plant             : werks_d;
  InterfaceType     : zchar20;
  @Event.context.attribute: 'xsappotype'
  PurchaseOrderType : bsart;
}
