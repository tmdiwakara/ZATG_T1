@EndUserText.label : 'Material Season Data - Projection View'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.usageType:{
    serviceQuality: #B,
    sizeCategory: #L,
    dataClass: #MASTER
}
@Metadata.allowExtensions: true
@Search.searchable: true

define root view entity Z_C_MDA_Material_Season
  provider contract transactional_query
  as projection on Z_R_MDA_Material_Season
  
{
  // Key Fields
  @Search.defaultSearchElement: true
  key UploadID,
  key MaterialNumber,
  
  
  // Old Season Information
  @EndUserText.label: 'Old Requirement Segment'
  OldReqSegment, // MDA-W0001 - FSD ammendment, add RequirementSegment
  
  @EndUserText.label: 'Old Season Year'
  OldSeasonYear,
  
  @EndUserText.label: 'Old Season'
  OldSeason,
  
  @EndUserText.label: 'Old Collection'
  OldCollection,
  
  @EndUserText.label: 'Old Theme'
  OldTheme,
  
  // New Season Information  
  @EndUserText.label: 'New Requirement Segment'
  NewReqSegment, // MDA-W0001 - FSD ammendment, add RequirementSegment
  
  @EndUserText.label: 'New Season Year'
  @Search.defaultSearchElement: true
  NewSeasonYear,
  
  @EndUserText.label: 'New Season'
  @Search.defaultSearchElement: true
  NewSeason,
  
  @EndUserText.label: 'New Collection'
  NewCollection,
  
  @EndUserText.label: 'New Theme'
  NewTheme,
  
  // Upload Information
  @EndUserText.label: 'Department'
  @Search.defaultSearchElement: true
  Department,
  
  @EndUserText.label: 'Upload Date'
  UploadDate,
  
  @EndUserText.label: 'Upload Time'
  UploadTime,
  
  @EndUserText.label: 'User ID'
  UserId,
  
  // Status Fields
  @EndUserText.label: 'Processing Status'
  ProcessingStatus,
  
  @EndUserText.label: 'Processing Status'
  @UI.textArrangement: #TEXT_ONLY
  ProcessingStatusText,
  
  @EndUserText.label: 'Season Update Status'
  SeasonUpdateStatus,
  
  @EndUserText.label: 'Season Update Status'
  @UI.textArrangement: #TEXT_ONLY
  SeasonUpdateStatusText,
  
  @EndUserText.label: 'Season Update Date'
  SeasonUpdateDate,
  
  @EndUserText.label: 'Season Update Time'
  SeasonUpdateTime,
  
  
  @EndUserText.label: 'Overall Status'
  @UI.textArrangement: #TEXT_ONLY
  OverallStatus,
  
  // Audit Fields
  @EndUserText.label: 'Created By'
  CreatedBy,
  
  @EndUserText.label: 'Created Date'
  CreatedDate,
  
  @EndUserText.label: 'Last Changed By'
  LastChangedBy,
  
  @EndUserText.label: 'Last Changed At'
  LastChangedAt,
  
  @EndUserText.label: 'Local Last Changed At'
  LocalLastChangedAt
}
