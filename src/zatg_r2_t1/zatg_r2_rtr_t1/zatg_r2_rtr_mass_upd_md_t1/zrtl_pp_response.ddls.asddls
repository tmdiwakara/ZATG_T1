@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Response for PP create/change'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zrtl_pp_response as select from zrtl_tb_prcpoint
{
    key file_id as FileId,
    attachment as Attachment,
    process as Process,
    mime_type as MimeType,
    file_name as FileName,
    response_flag as ResponseFlag,
    response_attachment as ResponseAttachment,
    no_product_created as NoProductCreated,
    markdown_name as MarkdownName,
    pp_id as PpId,
    created_by as CreatedBy,
    created_at as CreatedAt,
    last_changed_by as LastChangedBy,
    last_changed_at as LastChangedAt
}
