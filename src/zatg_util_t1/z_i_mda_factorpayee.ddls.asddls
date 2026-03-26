@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Factor Payee'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XL,
    dataClass: #MASTER
}
define view entity Z_I_MDA_FactorPayee
  as select from I_BuPaIdentification      as BupId
    inner join   I_SuplrBankDetailsByIntId as SupBk on BupId.BusinessPartner = SupBk.Supplier

  association [0..1] to I_BusinessPartner as _BusinessPartner on $projection.BusinessPartner = _BusinessPartner.BusinessPartner

{
  key BupId.BusinessPartner,
  key SupBk.BankCountry,
  key SupBk.Bank,
  key SupBk.BankAccount,  
  
    concat_with_space(
        concat_with_space(_BusinessPartner.OrganizationBPName1,
                          _BusinessPartner.OrganizationBPName2, 1), 
        concat_with_space(_BusinessPartner.OrganizationBPName3,
                          _BusinessPartner.OrganizationBPName4, 1),
                      1) as FactorPayeeName,

      _BusinessPartner
}
where
      BupId.BPIdentificationType   = 'ZIFPAY'
  and BupId.BPIdentificationNumber = 'YES'

//} where BupId.BPIdentificationType   = 'ZFPAY'
//    and BupId.BPIdentificationNumber = 'NO'
