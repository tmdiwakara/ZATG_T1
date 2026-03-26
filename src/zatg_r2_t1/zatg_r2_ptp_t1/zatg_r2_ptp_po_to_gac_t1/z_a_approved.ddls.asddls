/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_A_APPROVED ------------------------------------*
*CDS Description : Abstract view ------------------- --------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Asiri M (TM6535)  |  20250704  | DS4K902372      -----------*
*Description : Used to pass values to event as filters-------*
*------------------------------------------------------------*/
@EndUserText.label: 'Approved event payload'
define abstract entity Z_A_APPROVED
{
  @Event.context.attribute: 'xsapplant'
  Plant         : werks_d;
  @Event.context.attribute: 'xsappotype'
  PurchaseOrderType: bsart;
}
