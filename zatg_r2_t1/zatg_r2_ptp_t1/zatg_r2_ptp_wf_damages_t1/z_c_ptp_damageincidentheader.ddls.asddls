@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage Incident Header'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType.serviceQuality: #D
@ObjectModel.usageType.dataClass: #MIXED
@ObjectModel.usageType.sizeCategory: #L

define root view entity Z_C_PTP_DAMAGEINCIDENTHEADER
  provider contract transactional_query
  as projection on Z_R_PTP_DAMAGEINCIDENTHEADER
{
  key IncidentID,
      IncidentTitle,
      IncidentTitle_V,
      IncidentDetails,
      IncidentType,
      IncidentType_V,
      IncidentSource,
      DamageCode,
      Priority,
      Priority_V,
      IncidentStatus,
      @ObjectModel.text.element: [ 'CompanyCodeName' ]
      CompanyCode,
      CompanyCodeName,
      PurchaseOrg,
      @ObjectModel.text.element: [ 'PurchasingOrganizationName' ]
      PurchasingOrganizationName,
      @ObjectModel.text.element: [ 'PurchasingGroupName' ]
      PurchasingGroup,
      PurchasingGroupName,
      @ObjectModel.text.element: [ 'PlantName' ]
      Plant,
      PlantName,
      @ObjectModel.text.element: [ 'SupplierName' ]
      Supplier,
      SupplierName,
      Lgort,
      RespTeam,
      RespTeam_V,
      @ObjectModel.text.element: [ 'RespPersonName' ]
      RespPerson_V,
      @ObjectModel.text.element: [ 'RespPersonName' ]
      RespPerson,
      RespPersonName,
      RespPersonEmail,
      RespPersonStatus,
      ItemCount,

      Resolution,
      IncidentStatus_Code,
      UserAction,
      IsSubmitToNext,
      IsAddFromDocument,
      AttachmentMode,

      @ObjectModel.text.element: [ 'CreatedByName' ]
      CreatedBy,
      CreatedByName,
      CreatedAt,
      @ObjectModel.text.element: [ 'LastChangedByName' ]
      LastChangedBy,
      LastChangedByName,
      LastChangedAt,
      SessionUser,


      _Item        : redirected to composition child Z_C_PTP_DAMAGEINCIDENTITEM,
      _VendorEmail : redirected to composition child Z_C_PTP_WFDAMAGEVENDOREMAIL,
      _Details,
      _History

}
