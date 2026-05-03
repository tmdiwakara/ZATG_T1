@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage Code VH'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType: {
        serviceQuality: #C,
        sizeCategory: #M,
        dataClass: #MASTER
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'GoodsMovementReasonCode'
}

@UI.presentationVariant: [{ sortOrder: [{ by: 'GoodsMovementReasonCode', direction: #ASC }] }]
@Search.searchable: true
define view entity Z_I_PTP_DAMAGECODEVH
  as select from I_GoodsMovementReasonCodeText
{
      @UI.hidden: true
  key Language,
  key GoodsMovementType,
      @Search: {
        defaultSearchElement: true,
        ranking: #MEDIUM,
        fuzzinessThreshold: 0.8
      }
  key GoodsMovementReasonCode,
      GoodsMovementReasonName
}
where
  Language = $session.system_language
