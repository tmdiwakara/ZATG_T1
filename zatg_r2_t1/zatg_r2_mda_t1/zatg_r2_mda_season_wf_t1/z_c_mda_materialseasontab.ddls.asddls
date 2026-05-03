@EndUserText.label: 'Maintain Material Season Table'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_Mda_MaterialSeasonTab
  as projection on Z_I_Mda_MaterialSeasonTab
{
  key UploadId,
  key Matnr,
  FshSeasonYearOld,
  FshSeasonOld,
  FshCollectionOld,
  FshThemeOld,
  FshSeasonYear,
  FshSeason,
  FshCollection,
  FshTheme,
  SeasDept,
  UploadDate,
  UpdateTime,
  UserId,
  ProcStatus,
  SeasonUpdateStatus,
  SeasonUpdateDate,
  SeasonUpdateTime,
  CreatedBy,
  CreatedDate,
  @Consumption.hidden: true
  LastChangedBy,
  @Consumption.hidden: true
  LastChangedAt,
  LocalLastChangedAt,
  @Consumption.hidden: true
  SingletonID,
  _MaterialSeasoAll : redirected to parent Z_C_MdaMaterialSeasonTab_S
  
}
