/*-----------------------------------------------------------*
*CDS : Root View for PC Status ------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_R_PPM_PAYMENTCERTIFICATE ----------------------*
*CDS Description :Root View for PC Status--------------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: '##GENERATED ZPPM_PCSTATUS'
@ObjectModel.dataCategory: #TEXT
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_PPM_PCSTATUS
  as select from zppm_pcstatus as PCStatus
{
  key pc_status             as PcStatus,
      //  @Semantics.language: true
      //  cast ('E' as spras) as lang,
      @Semantics.text: true
      descr                 as Descr,
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      last_changed_by       as LastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      last_changed_at       as LastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      local_last_changed_at as LocalLastChangedAt

}
