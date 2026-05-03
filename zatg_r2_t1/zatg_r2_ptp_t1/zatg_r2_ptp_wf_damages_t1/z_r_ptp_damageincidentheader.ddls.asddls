@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Incident Header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #D
@ObjectModel.usageType.dataClass: #MIXED
@ObjectModel.usageType.sizeCategory: #L

define root view entity Z_R_PTP_DAMAGEINCIDENTHEADER
  as select from Z_I_PTP_DAMAGEINCIDENTHEADER
  association [1]    to Z_I_PTP_INCITEM_COUNT          as _ItemCount       on  $projection.IncidentID = _ItemCount.IncidentID
  association [0..*] to Z_I_USERVH                     as _UserName        on  _UserName.PersonFullName is not initial
  association [1]    to I_CompanyCode                  as _CompanyCode     on  $projection.CompanyCode = _CompanyCode.CompanyCode
  association [1]    to I_PurchasingOrganization       as _PurchaseOrg     on  $projection.PurchaseOrg = _PurchaseOrg.PurchasingOrganization
  association [1]    to I_PurchasingGroup              as _PurchasingGroup on  $projection.PurchasingGroup = _PurchasingGroup.PurchasingGroup
  association [1]    to I_Plant                        as _Plant           on  $projection.Plant = _Plant.Plant
  association [1]    to I_Supplier                     as _Supplier        on  $projection.Supplier = _Supplier.Supplier
  association [1]    to Z_I_PTP_DAMAGEWFUSER           as _RespPerson      on  $projection.IncidentType = _RespPerson.WFType
                                                                           and $projection.RespTeam     = _RespPerson.WFUserRole
                                                                           and $projection.RespPerson   = _RespPerson.ResponsiblePerson
  association [0..1] to Z_I_PTP_WFDAMAGELASTRESPPERSON as _PrevResp        on  $projection.IncidentID = _PrevResp.IncidentID
  association [0..*] to Z_C_PTP_WFDAMAGEHISTORY        as _History         on  $projection.IncidentID = _History.IncidentID
  association [0..*] to Z_I_PTP_INCIDENTINDETAIL       as _Details         on  $projection.IncidentID = _Details.IncidentID
  composition [0..*] of Z_I_PTP_DAMAGEINCIDENTITEM     as _Item
  composition [0..*] of Z_I_PTP_WFDAMAGEVENDOREMAIL    as _VendorEmail
{
  key IncidentID,
      //BpaWfId,
      IncidentTitle,
      IncidentTitle                                                as IncidentTitle_V,
      IncidentDetails,
      IncidentType,
      IncidentType                                                 as IncidentType_V,
      IncidentSource,
      DamageCode,
      _CompanyCode.CompanyCodeName,
      Priority,
      Priority                                                     as Priority_V,
      IncidentStatus,
      CompanyCode,
      PurchaseOrg,
      _PurchaseOrg.PurchasingOrganizationName,
      PurchasingGroup,
      _PurchasingGroup.PurchasingGroupName,
      Plant,
      _Plant.PlantName,
      Supplier,
      _Supplier.SupplierName,
      Lgort,
      Resolution,
      RespTeam,
      RespTeam                                                     as RespTeam_V,
      _PrevResp.RespPerson                                         as PrevRespPerson,
      RespPerson,
      RespPerson                                                   as RespPerson_V,
      _RespPerson.WFUser                                           as RespPersonEmail,
      _UserName[1: UserID = $projection.RespPerson].PersonFullName as RespPersonName,
      RespPersonStatus,

      _ItemCount.ItemCount,

      case IncidentStatus
        when 'OPEN' then 1
        when 'IN-PROGRESS' then 2
        when 'CLOSED' then 3
        else 0
        end                                                        as IncidentStatus_Code,
      cast('' as zchar10)                                          as UserAction,

      case
      when ( IncidentStatus = 'OPEN' and CreatedBy = $session.user ) then cast('X' as abap_boolean)
      when ( IncidentStatus = 'IN-PROGRESS' and RespPerson = $session.user) then cast('X' as abap_boolean)
      when ( IncidentStatus = 'IN-PROGRESS' and RespPersonStatus = 'DRAFT' and _PrevResp.RespPerson = $session.user ) then cast('X' as abap_boolean)
      else cast('' as abap_boolean)
      end                                                          as IsSubmitToNext,

      case
      when IncidentStatus = 'OPEN' and CreatedBy = $session.user then cast('X' as abap_boolean)
      else cast('' as abap_boolean)
      end                                                          as IsAddFromDocument,

      case
      when IncidentStatus = 'OPEN' and CreatedBy = $session.user then 'C'
      when IncidentStatus = 'IN-PROGRESS' and RespPerson = $session.user then 'C'
      else 'D'
      end                                                          as AttachmentMode,

      @Semantics.user.createdBy: true
      CreatedBy,
      _UserName[1:UserID=$projection.createdby].PersonFullName     as CreatedByName,
      @Semantics.systemDateTime.createdAt: true
      CreatedAt,
      @Semantics.user.lastChangedBy: true
      LastChangedBy,
      _UserName[1:UserID=$projection.LastChangedBy].PersonFullName as LastChangedByName,
      @Semantics.systemDateTime.lastChangedAt: true
      LastChangedAt,
      $session.user                                                as SessionUser,

      //Associations
      _Item,
      _Details,
      _History,
      _VendorEmail
}
