/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_A_OTC_COPYDECLARATIONMAIL   -------------------*
*CDS Description : Declaration info from S4H to LMD ---------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Sandaruwan Herath (TM6653)  |  20250716  | DS4K902360-------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@EndUserText.label: 'Copy Declaration Emails'
define abstract entity Z_A_OTC_COPYDECLARATIONMAIL
{
  @EndUserText.label: 'New Customer'
  Carrier : kunnr;
  @EndUserText.label: 'New EMail'
  Email : zad_smtpadr;
  
}
