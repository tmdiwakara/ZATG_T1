@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for CumulativeToDate'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_CumulativeToDate
  as select from I_WBSElementData_2  as WBSElement
   /// inner join   I_SalesDocumentItem as SalesDocumentItem on SalesDocumentItem.WBSElementInternalID = WBSElement.WBSElementInternalID
    inner join   I_JournalEntryItem  as JournalEntryItem  on WBSElement.WBSElement = JournalEntryItem.WBSElement

  //    inner join   I_SDDocumentMultiLevelProcFlow as _vbfa                 on  _vbfa.PrecedingDocument     = SalesDocumentItem.SalesDocument
  //                                                                         and _vbfa.PrecedingDocumentItem = SalesDocumentItem.SalesDocumentItem
  //    inner join   I_BillingDocumentBasic         as _BillingDocumentBasic on  _BillingDocumentBasic.BillingDocument = _vbfa.SubsequentDocument

  association [0..1] to Z_I_SETLEAF as _GLAccountSet on  _GLAccountSet.SetID        =       'ZPPMCVRREPORTVL'
                                                     //and JournalEntryItem.GLAccount = _GLAccountSet.SetRangeFromValue
                                                     and JournalEntryItem.GLAccount between _GLAccountSet.SetRangeFromValue and _GLAccountSet.SetRangeToValue

{
  WBSElement.WBSElementInternalID                   as WBSElement,
  //WBSElement.WBSElementExternalID                   as WBSElementExternalID,
  @Semantics.amount.currencyCode: 'TransactionCurrency'
  //JournalEntryItem.AmountInCompanyCodeCurrency     as CumulativeToDate,
  sum(JournalEntryItem.AmountInCompanyCodeCurrency) as CumulativeToDate,
  JournalEntryItem.CompanyCodeCurrency              as TransactionCurrency
  //JournalEntryItem.BusinessTransactionType,
  
  //JournalEntryItem.GLAccount
//   sum(_BillingDocumentBasic.TotalNetAmount) as CumulativeToDate,
//  _BillingDocumentBasic.TransactionCurrency
}
where
      JournalEntryItem.Ledger            = '0L'
  and JournalEntryItem.BusinessTransactionType = 'SD00'
  and _GLAccountSet.SetID                      is not null
group by
  WBSElement.WBSElementInternalID,
  JournalEntryItem.CompanyCodeCurrency
