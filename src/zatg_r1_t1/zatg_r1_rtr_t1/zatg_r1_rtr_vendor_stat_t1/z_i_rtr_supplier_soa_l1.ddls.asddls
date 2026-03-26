/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_SUPPLIER_SOA_L1--------------------------*
*CDS Description : Extract from T2 CDS Z_I_BSIK--------------*
*------------------------------------------------------------*
*Created---------- | ----Date----|Change#/Transport ---------*
*Asiri M (TM6535)  |  20250620  | DS4K901930 ----------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/

@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection for Z_I_BSIK'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_RTR_SUPPLIER_SOA_L1
  as select from Z_I_BSIK
  //left outer join  Z_C_Purdoclistinvoiceitem as _RSEG on Z_I_BSIK.OrgDocumentNum = _RSEG.InvoiceReference
  //and Z_I_BSIK.FiscalYear = _RSEG.InvoiceReferenceFiscalYear
{
  key  CompanyCode,
  key  Supplier,
  key  TransactType,
  key  SpecialGLInd,
  key  Clearing,
  key  ClrngDoc,
  key  Assignment,
  key  FiscalYear,
  key  DocumentNumber,
  key  Item,
       PostingDate,
       WBSElement,
       PaymentTerm,
       ReferenceDocument,
       //      left( ReferenceDocument, length( ReferenceDocument ) - 4 ) as OrgDocumentNum,
       left( ReferenceDocument, 10 ) as OrgDocumentNum,
       rfccur                         as CurrencyCode,
       @Semantics.amount.currencyCode: 'CurrencyCode'
       AmountInFuncCurcy,
       @Semantics.amount.currencyCode: 'CurrencyCode'
       AdvancePaid,
       @Semantics.amount.currencyCode: 'CurrencyCode'
       RetentionPayable

}
