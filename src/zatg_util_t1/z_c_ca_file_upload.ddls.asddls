@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'consumption View for File Upload'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_C_CA_FILE_UPLOAD
  provider contract transactional_query
  as projection on Z_R_CA_FILE_UPLOAD
{
  key FileId,
  key RicefId,
      Attachment,
      MimeType,
      FileName,
      FileStatus,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt
}
