@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Return Order Upload'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_C_OTC_MASSRETUPLOAD
  provider contract transactional_query
  as projection on Z_R_OTC_MASSRETUPLOAD
{
  key file_id,
  key vbeln,
  key posnr,
      status,
      remarks,
      exemode,
      @ObjectModel.text.element: [ 'CreatedByName' ]
      created_by,
      created_at,
      last_changed_by,
      last_changed_at,

      CreatedByName,

      /* Associations */
      _createdBy
}
