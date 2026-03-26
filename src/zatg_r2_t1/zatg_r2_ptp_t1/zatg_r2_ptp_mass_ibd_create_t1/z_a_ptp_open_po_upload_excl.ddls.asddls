@EndUserText.label: 'Abstract entity for the excel upload'
@Metadata.allowExtensions: true
define abstract entity Z_A_PTP_OPEN_PO_UPLOAD_EXCL
{
  mimeType    : abap.string(0);
  fileName    : abap.string(0);
  fileContent : abap.rawstring(0);
}
