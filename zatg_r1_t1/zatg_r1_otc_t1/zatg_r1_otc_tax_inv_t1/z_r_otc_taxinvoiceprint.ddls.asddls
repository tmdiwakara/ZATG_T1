@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tax Invoice Print'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_OTC_TAXINVOICEPRINT
  as select from I_BillingDocument as _vbrk
  association [0..*] to Z_I_OTC_INTER_BANKDETAIL as _BankDetail on _vbrk.CompanyCode = _BankDetail.CompanyCode
  association [0..*] to Z_I_OTC_TAXINV_BANK      as _InvBank    on $projection.CompanyCode = _InvBank.CompanyCode
{
  key _vbrk.BillingDocument,
      _vbrk.BillingDocument as BillingDocument_VH,
      _vbrk.BillingDocumentType,
      _vbrk.CompanyCode,
      case _vbrk.BillingDocumentType
      when 'ZG2' then 'CRDE'
      else 'TAX'
      end                   as FormType,
      case
      when (_BankDetail.CompanyCode is initial or _BankDetail.CompanyCode is null) then ''
       else 'X'
       end                  as IsValidDocument,

      _InvBank
}
