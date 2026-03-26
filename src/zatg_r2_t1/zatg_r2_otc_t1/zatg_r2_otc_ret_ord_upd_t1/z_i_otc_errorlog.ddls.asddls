@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Error Log Basic View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_ERRORLOG
  as select from zretord_log
{
      @EndUserText.label: 'File Id'
  key file_id,
      @EndUserText.label: 'Order Number'
  key vbeln,
      @EndUserText.label: 'Itm No.'
  key posnr,
      @EndUserText.label: 'Status'
      status,
      @EndUserText.label: 'Remarks'
      remarks,
      @EndUserText.label: 'Execution Mode'
      exemode,
      @EndUserText.label: 'Created By'
      created_by,
      @EndUserText.label: 'Created At'
      created_at,
      @EndUserText.label: 'Last Changed By'
      last_changed_by,
      @EndUserText.label: 'Last Changed At'
      last_changed_at,

      concat(vbeln, posnr) as UniqueKey
}
