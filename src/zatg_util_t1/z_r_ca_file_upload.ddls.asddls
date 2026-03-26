@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for File Upload'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_CA_FILE_UPLOAD
  as select from Z_I_CA_FILE_UPLOAD
{
  key FileId,
  key RicefId,
      Attachment,
      MimeType,
      FileName,
      FileStatus,
      @Semantics.user.createdBy: true
      CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      CreatedAt,
      @Semantics.user.lastChangedBy: true
      LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      LastChangedAt,

      cast(substring(cast(CreatedAt as zchar28), 1, 8) as datum)     as CreatedDate,
      cast(substring(cast(LastChangedAt as zchar28), 1, 8) as datum) as LastChangedDate
}
