@EndUserText.label: 'Tax Invoice Print Param'
define abstract entity Z_A_OTC_TAXINVOICEPRINT
{
  BillingDocument   : vbeln_vf;
  BankAccountNumber : fclm_bam_acc_num;
  FileStream        : zattachment;
}
