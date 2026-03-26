@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Mass Upload Excel File Info'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #M,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity Z_I_OTC_MASSRETUPLOADFILES
  as select from Z_I_CA_FILE_UPLOAD
  association [1] to Z_I_USERVH           as _CreatedBy on $projection.CreatedBy = _CreatedBy.UserID
  association [1] to Z_I_OTC_ERRORLOG_CAL as _LogSum    on $projection.FileId = _LogSum.file_id
{
  key FileId,
  key RicefId,
      Attachment,
      MimeType,
      FileName,
      FileStatus,
      case FileStatus
       when 'NEW' then 'Information'
       when 'SIMULATED' then 'Indication08'
       when 'PROCESSED' then 'Success'
       else 'None'
       end                      as RecordStatus,
      @ObjectModel.text.element: [ 'CreatedByName' ]
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,

      _CreatedBy.PersonFullName as CreatedByName,
      _LogSum.LogCount
}
where
      RicefId   = 'OTC-E-0004'
  and CreatedBy = $session.user
