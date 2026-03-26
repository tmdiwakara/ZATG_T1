@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: '##GENERATED Main DCBC Code'
define root view entity Z_R_OTC_DCBC_CODE
  as select from zotc_dcbc_code as BPCodes_DCBC
{
  key lfart              as Lfart,
  key description        as Description,
  key website            as Website,
  key courier_code       as CourierCode,
      courier_bp         as CourierBp,
      ecom_bscode        as EcomBscode,
      losp_bscode        as LospBscode,
      brok_bscode        as BrokBscode,
      expo_code          as ExpoCode,
      ecom_bname         as EcomBname,
      debit_credit       as DebitCredit,
      @Semantics.user.createdBy: true
      created_by         as CreatedBy,
      created_on         as CreatedOn,
      @Semantics.systemDateTime.createdAt: true
      created_at         as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      last_changed_by    as LastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      last_changed_at    as LastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      locallastchangedat as Locallastchangedat

}
