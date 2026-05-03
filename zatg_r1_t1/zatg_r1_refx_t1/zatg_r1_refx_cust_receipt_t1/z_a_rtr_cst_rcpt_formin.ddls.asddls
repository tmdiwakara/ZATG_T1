/*-----------------------------------------------------------*
*Deep Entity Incoming for PDF Fetch Service -----------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Tharindu Jayawardana (TM6847)  |  20250602  | DS4K901387----*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/

@EndUserText.label: 'Customer Receipt Form Input'
define root abstract entity z_a_rtr_cst_rcpt_formin
{
  key FormName  : abap.char( 100 );
      SendSFrc  : abap_boolean;

//      FormData  : composition [1..*] of z_a_rtr_cst_rcpt_params;
      
rCompCodes : composition [1..*] of z_a_rtr_cstrcpt_compcodes;
rCustomers : composition [0..*] of z_a_rtr_cstrcpt_customers;
rFiscYears : composition [0..*] of z_a_rtr_cstrcpt_fiscyears;
rDocDates  : composition [0..*] of z_a_rtr_cstrcpt_docdates;
racctDocs  : composition [0..*] of z_a_rtr_cstrcpt_acctdocs;
rastCntrts : composition [0..*] of z_a_rtr_cstrcpt_astcntrts;

//        FileStream : zdefilestream;
}
