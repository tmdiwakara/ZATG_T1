@AbapCatalog.sqlViewName: 'Z_I_MDAMATSEASON'
@AbapCatalog.compiler.compareFilter: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #L,
    dataClass: #MASTER
}
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Season Data'
@Metadata.ignorePropagatedAnnotations: true
/*------------------------------------------------------------------------
* Spec ID          : MDA-W0001
* Author           : MarimuthuV - Rizing
* Func owner       : Kalyan Lavu
* Date             : 09-09-2025
* TR Number        : DS4K904485
* Description      : CDS View for Staging table
*------------------------------------------------------------------------
*/
define view Z_I_MDA_MATERIAL_SEASON
  as select from zmda_season_mat
{
  key upload_id              as UploadId,
  key cast( matnr as matnr ) as Matnr,
      fsh_sgt_old            as ReqSegmentOld, // MDA-W0001 - FSD ammendment, add RequirementSegment
      fsh_season_year_old    as FshSeasonYearOld,
      fsh_season_old         as FshSeasonOld,
      fsh_collection_old     as FshCollectionOld,
      fsh_theme_old          as FshThemeOld,
      fsh_sgt                as ReqSegment, // MDA-W0001 - FSD ammendment, add RequirementSegment
      fsh_season_year        as FshSeasonYear,
      fsh_season             as FshSeason,
      fsh_collection         as FshCollection,
      fsh_theme              as FshTheme,
      seas_dept              as SeasDept,
      upload_date            as UploadDate,
      update_time            as UpdateTime,
      user_id                as UserId,
      proc_status            as ProcStatus,
      season_update_status   as SeasonUpdateStatus,
      season_update_date     as SeasonUpdateDate,
      season_update_time     as SeasonUpdateTime,
      created_by             as CreatedBy,
      created_date           as CreatedDate,
      last_changed_by        as LastChangedBy,
      last_changed_at        as LastChangedAt,
      local_last_changed_at  as LocalLastChangedAt
}
