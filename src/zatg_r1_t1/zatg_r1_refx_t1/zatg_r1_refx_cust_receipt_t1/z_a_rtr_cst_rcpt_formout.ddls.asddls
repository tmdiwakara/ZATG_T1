/*-----------------------------------------------------------*
*Deep Entity Outgoing for PDF Fetch Service -----------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Tharindu Jayawardana (TM6847)  |  20250602  | DS4K901387----*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/

@EndUserText.label: 'Customer Receipt Form Output'
define abstract entity z_a_rtr_cst_rcpt_formout
{
  FileStream : zdefilestream;
  SentSfrc   : abap.char( 1 );
  RetMessage : abap.char(200);
}
