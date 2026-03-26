/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_OUTBDELIVGISTATUSCHANGED                -----------------*
*CDS Description : Outb Deliv Goods Issue Status Changed     ------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250317     | DS4K901108       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Outb Deliv Goods Issue Status Changed'
define abstract entity Z_A_OUTBDELIVGISTATUSCHANGED
{
  DeliveryDocumentType           : lfart;

  @Event.qualifiesEventType      : true
  @Event.previousValue.element   : 'PrevOverallGoodsMovementStatus'
  @Event.context.attribute       : 'xsapgmstatus'
  OverallGoodsMovementStatus     : wbstk;

  PrevOverallGoodsMovementStatus : wbstk;

  SalesOrganization              : vkorg;

  SDDocumentCategory             : vbtypl;
}
