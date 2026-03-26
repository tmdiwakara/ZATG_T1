@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Create Template for Price Point'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZRTL_I_PP_Create_Template as select from zrtl_pp_mass_upl
{
    @EndUserText.label: 'Markdown Description'
    key cast( 'Markdown Description' as abap.char( 20 ) ) as MarkdownDescription,
    @EndUserText.label: 'Material'
    cast( 'Material' as abap.char( 20 ) ) as Material,
    @EndUserText.label: 'Sales Organization'
    cast( 'Sales Organization' as abap.char( 20 ) ) as Sales_org,
    @EndUserText.label: 'Distribution Channel'
    cast( 'Distribution Channel' as abap.char( 20 ) ) as DISTRIBUTION_CHANNEL,
    @EndUserText.label: 'Price List'
    cast( 'Price List' as abap.char( 20 ) ) as PRICE_LIST,
    @EndUserText.label: 'Site Id'
    cast( 'Site Id' as abap.char( 20 ) ) as SITE_ID,
    @EndUserText.label: 'Fixed Price'
    cast( 'Fixed Price' as abap.char( 20 ) ) as FIXED_PRICE,
    @EndUserText.label: 'Markdown Percentage'
    cast( 'Markdown Percentage' as abap.char( 20 ) ) as MARKDOWN_PERCENTAGE,
    @EndUserText.label: 'Start Date(DDMMYYYY)'
    cast( 'Start Date(DDMMYYYY)' as abap.char( 20 ) ) as START_DATE,
    @EndUserText.label: 'End Date(DDMMYYYY)'
    cast( 'End Date(DDMMYYYY)' as abap.char( 20 ) ) as END_DATE
}
