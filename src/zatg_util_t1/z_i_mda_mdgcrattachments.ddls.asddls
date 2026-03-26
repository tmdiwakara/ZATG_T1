@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MDG Change Request Attachment Handling'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #CUSTOMIZING
}
define view entity Z_I_MDA_MDGCrAttachments
  as select from ztmda_cr_attach
{
  key model        as Model,
  key boundary_app as BoundaryApplication,
  key dms_doctyp   as DMSDocumentType,
  key counter      as Counter,
      boundary_lbl as BoundaryLabel,
      mandatory    as Mandatory,
      naming_key   as UniqueIdentifier,
      entity       as Entity,
      prefix       as Prefix
}
