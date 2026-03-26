/*-----------------------------------------------------------*
*CDS : CDS view for Variation Adition -----------------------*
*------------------------------------------------------------*
*CDS Name :Z_I_PPM_PO_VARIATION -----=------------------*
*CDS Description :CDS view for PO Variation  ------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  2026-01-12  | DS4K908781--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Variation Adition'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_PO_VARIATION as select from I_PurchaseOrderItemAPI01

association [1] to Z_I_PPM_ORIGINALCONTRACT as _OrgnlContract on $projection.PurchaseOrder = _OrgnlContract.PurchaseOrder
{
    
    key PurchaseOrder,
    @Semantics.amount.currencyCode : 'DocumentCurrency'
    sum( case when IsReturnsItem = 'X' then NetAmount*-1 else NetAmount end) as ContractVariationAmount,
    
    DocumentCurrency
    
}
where _OrgnlContract.PurchaseOrder = PurchaseOrder and _OrgnlContract.MinPurchaseOrderItem <> PurchaseOrderItem
and PurchasingDocumentDeletionCode is initial

group by PurchaseOrder,DocumentCurrency
