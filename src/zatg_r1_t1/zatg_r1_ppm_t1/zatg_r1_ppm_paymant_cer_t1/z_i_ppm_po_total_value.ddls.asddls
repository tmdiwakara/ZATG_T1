/*-----------------------------------------------------------*
*CDS : CDS view for PO Total Value -----------------------*
*------------------------------------------------------------*
*CDS Name :Z_I_PPM_PO_TOTAL_VALUE -----=------------------*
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
define view entity Z_I_PPM_PO_TOTAL_VALUE as select from I_PurchaseOrderItemAPI01

{

    key PurchaseOrder,
    @Semantics.amount.currencyCode : 'DocumentCurrency'
    sum( case when IsReturnsItem = 'X' then NetAmount*-1 else NetAmount end) as TotalContractAmount,
    
    DocumentCurrency
    
}

where PurchasingDocumentDeletionCode is initial

group by PurchaseOrder,DocumentCurrency
