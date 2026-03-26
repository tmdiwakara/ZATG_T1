@EndUserText.label : 'Material Season Data - Root View'
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
  serviceQuality: #B,
  sizeCategory: #L,
  dataClass: #MASTER
}
define root view entity Z_R_MDA_Material_Season
  as select from zmda_season_mat
{
      // Key Fields
  key upload_id             as UploadID,
  key matnr                 as MaterialNumber,

      // Old Season Data (from FSH_SEASONS_MAT)
      fsh_sgt_old           as OldReqSegment, // MDA-W0001 - FSD ammendment, add RequirementSegment
      fsh_season_year_old   as OldSeasonYear,
      fsh_season_old        as OldSeason,
      fsh_collection_old    as OldCollection,
      fsh_theme_old         as OldTheme,

      // New Season Data (from Upload File)
      fsh_sgt               as NewReqSegment, // MDA-W0001 - FSD ammendment, add RequirementSegment
      fsh_season_year       as NewSeasonYear,
      fsh_season            as NewSeason,
      fsh_collection        as NewCollection,
      fsh_theme             as NewTheme,

      // Upload Information
      seas_dept             as Department,
      upload_date           as UploadDate,
      update_time           as UploadTime,
      @Semantics.user.createdBy: true
      user_id               as UserId,

      // Processing Status Fields
      proc_status           as ProcessingStatus,
      season_update_status  as SeasonUpdateStatus,
      season_update_date    as SeasonUpdateDate,
      season_update_time    as SeasonUpdateTime,

      // Audit Fields
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.businessDate.at: true
      created_date          as CreatedDate,
      @Semantics.user.localInstanceLastChangedBy: true
      last_changed_by       as LastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      last_changed_at       as LastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,

      // Status Descriptions (Calculated Fields)
      case proc_status
        when 'I' then 'Initial'
        when 'P' then 'Processing'
        when 'S' then 'Success'
        when 'E' then 'Error'
        when ' ' then 'Pending' //"Add line" MDA-W0001 - FSD amendment, add RequirementSegment
        else 'Unknown'
      end                   as ProcessingStatusText,

      case season_update_status
        when 'P' then 'Pending'
        when 'U' then 'Updated'
        when 'F' then 'Failed'
        when ' ' then 'Pending' //"Add line" MDA-W0001 - FSD amendment, add RequirementSegment
        else 'Unknown'
      end                   as SeasonUpdateStatusText,

      // Processing Progress Indicator
      case
        when proc_status = 'S' and season_update_status = 'U' then 'Completed'
        when proc_status = 'P' then 'In Progress'
        when proc_status = 'E' or season_update_status = 'F' then 'Failed'
        else 'Pending'
      end                   as OverallStatus
}
