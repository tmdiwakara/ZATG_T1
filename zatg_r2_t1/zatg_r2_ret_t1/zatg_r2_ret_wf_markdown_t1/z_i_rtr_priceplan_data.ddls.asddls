@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for price data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RTR_PRICEPLAN_DATA
  as select from Z_I_RTR_WRF_PPW_PPDART
{
  key Guid,
      Parent,
      Avpos,
      Vkorg,
      Vtweg,
      Usrgrp,
      Matnr,
      Vrkme,
      PpdArt,
      VkkabMdp,
      PosOk,
      Deakt,
      Satnr,
      BudgetNr,
      ProcessId,
      Saiso,
      Saisj,
      Fashgrd,
      Saity,
      DepArt,
      MeRegel,
      //PlndSalesQty,
      PriceCalcTyp,
      OrgsetId,
      HierId,
      Creationdate,
      Matkl,
      Node01,
      Node02,
      Node03,
      Node04,
      Node05,
      Node06,
      Node07,
      Node08,
      Node09,
      Node10,
      FshSeasonYear,
      FshSeason,
      FshCollection,
      FshTheme,
      MultSeasAssign
}
