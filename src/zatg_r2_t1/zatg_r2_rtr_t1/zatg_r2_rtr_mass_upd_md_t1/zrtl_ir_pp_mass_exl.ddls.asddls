@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root Entity for Excel'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZRTL_IR_PP_MASS_EXL as select from ZRTL_I_PP_MASS_EXL
{
    key Process,
    Attachment
}
