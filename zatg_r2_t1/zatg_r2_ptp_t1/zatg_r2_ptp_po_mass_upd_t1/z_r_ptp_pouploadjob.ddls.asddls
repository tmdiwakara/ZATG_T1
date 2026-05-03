@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PTP PO Upload Job - Interface View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
  serviceQuality: #X,
  sizeCategory: #S,
  dataClass: #MIXED
}
define root view entity Z_R_PTP_POUPLOADJOB
  as select from    zptp_poupld_job       as job
//    left outer join Z_I_CA_PARAMETERTABLE as _Param on  job.status        = cast(
//      _Param.PropSeq                      as abap.char(
//                             1
//                           )
//    )
//                                                    and _Param.RicefId    = 'PTP-E0002'
//                                                    and _Param.ActionCode = 'JOB_STATUS'
                                                    
    composition of Z_I_PTP_PoUploadRow as _PoUploadRows
{
  key job.job_id                as JobId,
      job.file_id               as FileId,
      job.user_id               as UserId,
      job.created_at            as CreatedAt,
      job.updated_at            as UpdatedAt,
      job.status                as Status,

      // Status text derivation
      //_Param.PropertyDesc1      as StatusText,

      // Admin fields
      job.last_changed_by       as LastChangedBy,
      job.last_changed_at       as LastChangedAt,
      job.local_last_changed_at as LocalLastChangedAt,
      
      _PoUploadRows
}
