@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Multiplier Constants'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_C_PPM_MPLR_CONSTANTS
  as select from Z_I_PPM_PurchaseDocumentItem as PurchaseDocumentItem
    

  left outer join Z_I_PPM_PurchaseDocumentHeader as PurchaseDocumentHeader
    on PurchaseDocumentItem.PurchaseOrder = PurchaseDocumentHeader.PurchaseOrder

  left outer join Z_I_CndnTypeTaxClassification as CndnTypeTaxClassification
    on  CndnTypeTaxClassification.TaxCode          = PurchaseDocumentItem.TaxCode
    and CndnTypeTaxClassification.DepartureCountry = 'AE'

  left outer join Z_I_ConditionsItem as ConditionsItem
    on ConditionsItem.ConditionRecord = CndnTypeTaxClassification.ConditionRecord

{
  key PurchaseDocumentItem.PurchaseOrder,
  key PurchaseDocumentItem.PurchaseOrderItem,

      // Retention Percentage
      division( cast( PurchaseDocumentItem.RetentionPct as abap.dec(5,2) ), 100, 2 )
        as RETPC,

      // Retention Type
      PurchaseDocumentHeader.RetentionInd
        as RETTP,

      // Tax Percentage
      division(
        cast(
          division( cast( ConditionsItem.ConditionAmount as abap.dec(11,5) ), 10, 5 )
          as abap.dec(11,5)
        ), 100, 5
      ) as TAXPCT
}
