@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'enhancement framework detail'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity Z_C_ENH_DETAIL
  as projection on Z_I_ENH_DETAIL
{
  key EnhID,
  key SeqNo,
      Flt1,
      FltV1,
      Flt2,
      FltV2,
      Flt3,
      FltV3,
      Flt4,
      FltV4,
      Flt5,
      FltV5,
      Active,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      /* Associations */
      _EnhHeader : redirected to parent Z_C_ENH_HEADER
}
