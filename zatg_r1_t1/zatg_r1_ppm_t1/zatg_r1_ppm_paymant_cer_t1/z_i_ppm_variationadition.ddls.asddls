/*-----------------------------------------------------------*
*CDS : CDS view for Variation Adition -----------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_PPM_VariationAdition -----=------------------*
*CDS Description :CDS view for Variation Adition ------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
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
define view entity Z_I_PPM_VariationAdition as select from Z_I_PurchaseOrderVersion
{
    
    key PurchaseOrder,
    @Semantics.amount.currencyCode : 'Currency'
    sum(ValueChangeDueToVersion) as VariationAdition,
    Currency
    
}
where PurchasingDocumentCatergory = 'F' and Version <> '00000000' and ReasonForChange = 'Z001'
group by PurchaseOrder,Currency
