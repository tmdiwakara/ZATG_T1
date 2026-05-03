@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sales Document First Item'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_PPM_SalesDocumentFirstItem as select from I_SalesDocumentItem 
{

   SalesDocument,
   min (SalesDocumentItem) as FirstItem 
} 
group by SalesDocument
