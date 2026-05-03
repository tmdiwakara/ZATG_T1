@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for File Upload'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #B,
    sizeCategory: #S,
    dataClass: #MASTER
}
define view entity Z_I_CA_FILE_UPLOAD
  as select from zca_file_upload
{
  key file_id         as FileId,
  key ricef_id        as RicefId,
      attachment      as Attachment,
      mime_type       as MimeType,
      file_name       as FileName,
      file_status     as FileStatus,
      created_by      as CreatedBy,
      created_at      as CreatedAt,
      last_changed_by as LastChangedBy,
      last_changed_at as LastChangedAt
}
