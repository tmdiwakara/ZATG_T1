@EndUserText.label: 'Copy Parameters for Document Status Update'
define abstract entity Z_A_OTC_COPYDOCSTPARA
{
  @EndUserText.label: 'New Boundary App'
  BoundApp : ZBOUNDARY_APP;
  @EndUserText.label: 'New Document Cat.'
  DocCategory : VBTYPL;
  @EndUserText.label: 'New Status'
  Status : ZOTC_DOC_ST_STATUS;
  @EndUserText.label: 'New Parameter'
  Param : ZOTC_DOC_ST_PARAM;
  @EndUserText.label: 'New Sequence No.'
  SeqNo : ZOTC_DOC_ST_SEQ;
  
}
