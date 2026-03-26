@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'DCBC Business codes'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_DCBC_CODES as select from zotc_dcbc_code
{
   key lfart as Lfart,
   key description as Description,
   key website as Website,
   key courier_code as CourierCode,
   courier_bp as CourierBp,
   ecom_bscode as EcomBscode,
   losp_bscode as LospBscode,
   brok_bscode as BrokBscode,
   expo_code as ExpoCode,
   ecom_bname as EcomBname,
   debit_credit as DebitCredit,
   created_by as CreatedBy,
   created_on as CreatedOn,
   created_at as CreatedAt,
   last_changed_by as LastChangedBy,
   last_changed_at as LastChangedAt,
   locallastchangedat as Locallastchangedat
}
