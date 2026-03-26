@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PTP PO Upload Job - Interface View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
  serviceQuality: #X,
  sizeCategory: #S,
  dataClass: #MIXED
}
define root view entity Z_I_PTP_PoUploadJob
  as select from    Z_R_PTP_POUPLOADJOB       as job
    left outer join Z_I_CA_PARAMETERTABLE as _Param on  job.Status        = cast(
      _Param.PropSeq                      as abap.char(
                             1
                           )
    )
                                                    and _Param.RicefId    = 'PTP-E0002'
                                                    and _Param.ActionCode = 'JOB_STATUS'

{

      key job.JobId,
      job.FileId,
      job.UserId,
      job.CreatedAt,
      job.UpdatedAt,
      job.Status,
      // Status text derivation
      _Param.PropertyDesc1      as StatusText,
      
      job._PoUploadRows
}
