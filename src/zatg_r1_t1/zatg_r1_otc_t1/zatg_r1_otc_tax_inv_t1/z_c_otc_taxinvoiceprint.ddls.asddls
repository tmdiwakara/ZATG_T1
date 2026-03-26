@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tax Invoice Print'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_OTC_TAXINVOICEPRINT
  provider contract transactional_query
  as projection on Z_R_OTC_TAXINVOICEPRINT
{
  key BillingDocument,

      @EndUserText.label: 'Invoice Number'
      @Consumption.valueHelpDefinition: [{ entity:{name: 'Z_I_OTC_INVOICEPRINT_INVVH', element: 'BillingDocument'}, useForValidation: true }]
      BillingDocument_VH,
      CompanyCode,
      IsValidDocument,

      /* Associations */
      _InvBank
}
