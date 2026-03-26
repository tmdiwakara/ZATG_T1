@EndUserText.label: 'Product Registration Excel Template'
//---------------------------------------------------------------------
// DDL Name        : Z_A_PTP_PRODREG_EXCEL
// Description     : Abstract entity for Product Registration Excel upload template
// Transport       : DS4K905788
// Author          : A.A. Vidura
// Date            : 20251016
// Functional Area : PTP - PO Mass Upload
//---------------------------------------------------------------------
define abstract entity Z_A_PTP_PRODREG_EXCEL
{
  @EndUserText.label : 'Material Number'
  material        : matnr;

  @EndUserText.label : 'Kuwait MOH Status'
  kuwait_moh      : mmsta;

  @EndUserText.label : 'Kuwait PAI Status'
  kuwait_pai      : mmsta;

  @EndUserText.label : 'Bahrain MOH Status'
  bahrain_moh     : mmsta;

  @EndUserText.label : 'Oman MQC Status'
  oman_mqc        : mmsta;

  @EndUserText.label : 'UAE DM Status'
  uae_dm          : mmsta;

  @EndUserText.label : 'UAE MOIAT Status'
  uae_moiat       : mmsta;

  @EndUserText.label : 'KSA SABER Status'
  ksa_saber       : mmsta;

  @EndUserText.label : 'KSA GSO Status'
  ksa_gso         : mmsta;

  @EndUserText.label : 'KSA SFDA Status'
  ksa_sfda        : mmsta;

  @EndUserText.label : 'Qatar QOS Status'
  qatar_qos       : mmsta;
}
