@EndUserText.label: 'Material Season Table'
@AccessControl.authorizationCheck: #CHECK
define view entity Z_I_Mda_MaterialSeasonTab
  as select from zmda_season_mat
  association to parent Z_I_MdaMaterialSeasonTab_S as _MaterialSeasoAll on $projection.SingletonID = _MaterialSeasoAll.SingletonID
{
  key upload_id as UploadId,
  key matnr as Matnr,
  fsh_season_year_old as FshSeasonYearOld,
  fsh_season_old as FshSeasonOld,
  fsh_collection_old as FshCollectionOld,
  fsh_theme_old as FshThemeOld,
  fsh_season_year as FshSeasonYear,
  fsh_season as FshSeason,
  fsh_collection as FshCollection,
  fsh_theme as FshTheme,
  seas_dept as SeasDept,
  upload_date as UploadDate,
  update_time as UpdateTime,
  user_id as UserId,
  proc_status as ProcStatus,
  season_update_status as SeasonUpdateStatus,
  season_update_date as SeasonUpdateDate,
  season_update_time as SeasonUpdateTime,
  @Semantics.user.createdBy: true
  created_by as CreatedBy,
  @Semantics.systemDateTime.createdAt: true
  created_date as CreatedDate,
  @Semantics.user.localInstanceLastChangedBy: true
  last_changed_by as LastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  last_changed_at as LastChangedAt,
  @Semantics.systemDateTime.lastChangedAt: true
  local_last_changed_at as LocalLastChangedAt,
  1 as SingletonID,
  _MaterialSeasoAll
  
}
