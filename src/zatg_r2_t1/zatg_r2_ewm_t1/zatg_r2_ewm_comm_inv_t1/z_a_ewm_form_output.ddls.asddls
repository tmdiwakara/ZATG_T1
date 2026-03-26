/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_EWM_FORM_OUTPUT      ------------------------------------*
*CDS Description : Abstract view for CDS-Form donwnload      ------------*
*RICEF ID : EWM-F0079 - Print Commercial Invoice                         *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Jayasri Suresh (TM6529)            |  20251007     | DS4K905207       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Form donwnload'
define abstract entity Z_A_EWM_FORM_OUTPUT
{
  FileStreamPL : zdefilestream;
  FileStreamCI : zdefilestream;
}
