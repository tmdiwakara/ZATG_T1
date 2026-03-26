/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_A_OTC_COPYDECLARATIONMAIL   -------------------*
*CDS Description : Declaration info from S4H to LMD ---------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Sandaruwan Herath (TM6382)  |  20251017  | DS4K902360-------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@EndUserText.label: 'Copy Declaration Emails'
define abstract entity Z_A_COPYMNGDECLMAIL
{
  @EndUserText.label: 'New Customer'
  Carrier : kunnr;
}
