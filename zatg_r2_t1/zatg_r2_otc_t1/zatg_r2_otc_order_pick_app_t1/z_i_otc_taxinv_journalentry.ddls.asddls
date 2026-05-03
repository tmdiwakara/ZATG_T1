/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_TAXINV_JOURNALENTRY------------------------------------*
*CDS Description : Journal Entry Details for Tax Invoice-------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Journal Entry Details for Tax Invoice'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_TAXINV_JOURNALENTRY
  as select distinct from I_SalesDocument   as SalesDocument
    inner join            Z_I_OTC_ORDPAYMNT as OrderPayment on  SalesDocument.SalesDocument = OrderPayment.SalesOrder
                                                            and OrderPayment.TranscnType    = 'CREATE'
    left outer join       I_JournalEntry    as JournalEntry on  JournalEntry.CompanyCode        = SalesDocument.BillingCompanyCode
                                                            and JournalEntry.FiscalYear         = substring(
      SalesDocument.BillingDocumentDate, 1, 4
    )
                                                            and JournalEntry.AccountingDocument = OrderPayment.FiDocnumber
{
  key SalesDocument.SalesDocument,
      OrderPayment.FiDocnumber,
      OrderPayment.TaxdocUrl,
      JournalEntry.CompanyCode,
      JournalEntry.FiscalYear,
      JournalEntry.AccountingDocument,
      JournalEntry.AccountingDocumentType,
      JournalEntry.DocumentDate,
      JournalEntry.PostingDate,
      JournalEntry.AccountingDocumentCreationDate,
      JournalEntry.CreationTime,
      JournalEntry.DocumentReferenceID
}
