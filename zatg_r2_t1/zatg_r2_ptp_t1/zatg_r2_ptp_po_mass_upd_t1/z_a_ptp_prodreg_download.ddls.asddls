@EndUserText.label: 'Product Registration Download Parameters'
//---------------------------------------------------------------------
// DDL Name        : Z_A_PTP_PRODREG_DOWNLOAD
// Description     : Parameter entity for template download with selection criteria
// Transport       : DS4K905788
// Author          : A.A. Vidura
// Date            : 20251016
// Functional Area : PTP - PO Mass Upload
//---------------------------------------------------------------------
define abstract entity Z_A_PTP_PRODREG_DOWNLOAD
{
  @EndUserText.label : 'Material Number'
  material             : matnr;
  
  @EndUserText.label : 'Kuwait MOH Status'
  kuwait_moh_status    : mmsta;
  
  @EndUserText.label : 'Bahrain MOH Status'
  bahrain_moh_status   : mmsta;
  
  @EndUserText.label : 'Oman MQC Status'
  oman_mqc_status      : mmsta;
  
  @EndUserText.label : 'UAE DM Status'
  uae_dm_status        : mmsta;
  
  @EndUserText.label : 'KSA SABER Status'
  ksa_saber_status     : mmsta;
  
  @EndUserText.label : 'Qatar QOS Status'
  qatar_qos_status     : mmsta;
}
