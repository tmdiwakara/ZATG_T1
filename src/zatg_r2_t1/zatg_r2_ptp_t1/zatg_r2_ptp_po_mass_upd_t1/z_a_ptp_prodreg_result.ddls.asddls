/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_PRODREG_RESULT  -------------------------------------*
*CDS Description : Product Registration Action Result Structure ---------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Your Name                          |  20251016     | [Transport]      --*
*Description : Output structure for ProcessExcel action -----------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Product Registration Upload Result'
define abstract entity Z_A_PTP_PRODREG_RESULT
{
  @EndUserText.label: 'Row Number'
  row_number        : abap.int4;
  
  @EndUserText.label: 'Material'
  material          : abap.char(40);
  
  @EndUserText.label: 'Kuwait MOH Status'
  kuwait_moh        : mmsta;
  
  @EndUserText.label: 'Kuwait PAI Status'
  kuwait_pai        : mmsta;
  
  @EndUserText.label: 'Bahrain MOH Status'
  bahrain_moh       : mmsta;
  
  @EndUserText.label: 'Oman MQC Status'
  oman_mqc          : mmsta;
  
  @EndUserText.label: 'UAE DM Status'
  uae_dm            : mmsta;
  
  @EndUserText.label: 'UAE MOIAT Status'
  uae_moiat         : mmsta;
  
  @EndUserText.label: 'KSA SABER Status'
  ksa_saber         : mmsta;
  
  @EndUserText.label: 'KSA GSO Status'
  ksa_gso           : mmsta;
  
  @EndUserText.label: 'KSA SFDA Status'
  ksa_sfda          : mmsta;
  
  @EndUserText.label: 'Qatar QOS Status'
  qatar_qos         : mmsta;
  
  @EndUserText.label: 'Status'
  status            : abap.char(1); // 'S'uccess, 'E'rror, 'W'arning
  
  @EndUserText.label: 'Message Type'
  message_type      : abap.char(1);
  
  @EndUserText.label: 'Message'
  message           : abap.char(220);
  
  @EndUserText.label: 'Field Name'
  field_name        : abap.char(30);
}
