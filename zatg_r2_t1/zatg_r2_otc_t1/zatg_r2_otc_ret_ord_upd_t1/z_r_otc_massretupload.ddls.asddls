/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_R_OTC_ERROR_LOG  --------------------------------------*
*CDS Description : RETORD Excel Form Template               ------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Venkataramrieddy V (TM6955)   |  20250721     |      --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/

@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.viewEnhancementCategory: [#NONE]
@EndUserText.label: 'Return Order Error Log'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
   serviceQuality: #X,
   sizeCategory: #S,
   dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity Z_R_OTC_MASSRETUPLOAD
  as select from zretord_log
  association [1] to Z_I_USERVH as _createdBy on $projection.created_by = _createdBy.UserID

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
      @EndUserText.label: 'Created by'
      @Semantics.user.createdBy: true
      created_by,
      @EndUserText.label: 'Created at'
      @Semantics.systemDateTime.createdAt: true
      created_at,
      @EndUserText.label: 'Last changed by'
      @Semantics.user.lastChangedBy: true
      last_changed_by,
      @EndUserText.label: 'Last changed at'
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at,

      _createdBy.PersonFullName as CreatedByName,

      _createdBy
}
