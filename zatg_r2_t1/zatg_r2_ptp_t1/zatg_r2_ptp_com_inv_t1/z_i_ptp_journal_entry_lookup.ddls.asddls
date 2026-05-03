@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Lookup view for journal entry posting'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_I_PTP_JOURNAL_ENTRY_LOOKUP
  as select distinct from I_SalesDocument                as vbkd
    inner join            I_SDDocumentMultiLevelProcFlow as vbfa on vbkd.SalesDocument = vbfa.PrecedingDocument
    inner join            I_SalesDocumentItem            as vbap on vbkd.SalesDocument = vbap.SalesDocument
    inner join            I_Product                      as mara on vbap.Material = mara.Product
    left outer join       I_BillingDocumentBasic         as vbrk on vbrk.BillingDocument = vbfa.SubsequentDocument
    left outer join       I_ProductPlantBasic            as marc on vbap.Material = marc.Product
{
  key vbkd.SalesDocument                    as SalesDocument,
  key vbap.SalesDocumentItem                as SalesDocumentItem,
      vbkd.PurchaseOrderByCustomer          as PurchaseOrderByCustomer,
      vbfa.SubsequentDocument               as Reference3IDByBusinessPartner,
      vbkd.TransactionCurrency              as AmountInTransactionCurrency,
      vbkd.DistributionChannel              as DistributionChannel,
      vbkd.SalesOrganization                as SalesOrganization,
      vbkd.BillingCompanyCode               as CompanyCode,
      vbap.Material                         as Material,
      vbap.Plant                            as Plant,
      vbap.ZZ1_DIGILOC_SDI                  as DigitalLocationId,
      vbrk.BillingDocumentType              as BillingType,
      mara.Brand                            as Reference2IDByBusinessPartner,
      marc.ZZ1_Stown_PLT                    as Ownership,
      cast( '1110111001' as abap.char(10) ) as ProfitCenter
//      cast( '' as abap.char( 256 ) ) as Message,
//      cast( '' as abap.char( 1 ) ) as IsError
//      cast( ' ' as abap.char(10) )          as Supplier
}
where
  vbfa.SubsequentDocumentCategory = 'M'
