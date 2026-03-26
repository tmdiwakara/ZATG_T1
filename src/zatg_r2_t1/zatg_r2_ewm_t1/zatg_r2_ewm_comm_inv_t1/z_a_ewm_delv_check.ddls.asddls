/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_EWM_DELV_INPUT      ------------------------------------*
*CDS Description : Abstract view for CDS-Form donwnload      ------------*
*RICEF ID : EWM-F0079 - Print Commercial Invoice                         *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Jayasri Suresh (TM6529)            |  20251007     | DS4K905207       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Delivery Structure'
define abstract entity Z_A_EWM_DELV_CHECK
{
  key OrderNo : vbeln_vl;
      _DelvIn : association to parent Z_A_EWM_DELV_INPUT;
}
