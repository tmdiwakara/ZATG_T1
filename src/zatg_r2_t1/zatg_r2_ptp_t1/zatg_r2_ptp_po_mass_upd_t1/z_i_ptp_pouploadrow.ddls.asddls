@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
  serviceQuality: #X,
  sizeCategory: #S,
  dataClass: #MIXED
}
@EndUserText.label: 'PO Upload Row'
define view entity Z_I_PTP_PoUploadRow
  as select from zptp_poupld_row
  association to parent Z_R_PTP_POUPLOADJOB as _Job on $projection.JobId = _Job.JobId
{
  key job_id                 as JobId,
  key row_number             as RowNumber,
  
      // PO Data
      po_number              as PoNumber,
      po_item                as PoItem,
      
      // Material Data
      variant_material       as VariantMaterial,
      material_type          as MaterialType,
      merchandise_category   as MerchandiseCategory,
      brand                  as Brand,
      country_of_origin      as CountryOfOrigin,
      remaining_shelf_life   as RemainingShelfLife,
      serialization_required as SerializationRequired,
      serial_no_profile      as SerialNoProfile,
      description            as Description,
      
      // Hierarchy
      hierarchy_level_1      as HierarchyLevel1,
      hierarchy_level_2      as HierarchyLevel2,
      hierarchy_level_3      as HierarchyLevel3,
      hierarchy_level_4      as HierarchyLevel4,
      hierarchy_level_5      as HierarchyLevel5,
      hierarchy_level_6      as HierarchyLevel6,
      hierarchy_level_7      as HierarchyLevel7,
      hierarchy_level_8      as HierarchyLevel8,
      hierarchy_level_9      as HierarchyLevel9,
      
      // Season/Collection
      requirement_segment    as RequirementSegment,
      season_year            as SeasonYear,
      season                 as Season,
      season_collection      as SeasonCollection,
      theme                  as Theme,
      
      // Supplier Data
      supplier               as Supplier,
      supplier_vpn           as SupplierVpn,
      ati_vpn                as AtiVpn,
      supplier_color         as SupplierColor,
      supplier_size          as SupplierSize,
      ati_color              as AtiColor,
      ati_size               as AtiSize,
      ean                    as Ean,
      assortment             as Assortment,
      
      // Pricing
      net_price              as NetPrice,
      manual_net_price       as ManualNetPrice,
      
      // PO Header Data
      document_type          as DocumentType,
      purchase_org           as PurchaseOrg,
      purchase_group         as PurchaseGroup,
      item_category          as ItemCategory,
      plant                  as Plant,
      quantity               as Quantity,
      reference_po           as ReferencePo,
      oc_reference           as OcReference,
      
      // Processing Status
      mdg_result             as MdgResult,
      status                 as Status,
      phase                  as Phase,
      
      // Status text
      case status
        when 'P' then 'Pending'
        when 'R' then 'Running'
        when 'S' then 'Success'
        when 'E' then 'Error'
        when 'W' then 'Warning'
        when 'V' then 'Validated'
        else 'Unknown'
      end                    as StatusText,
      
      // Criticality for UI
      case status
        when 'S' then 3  // Green
        when 'E' then 1  // Red
        when 'W' then 2  // Yellow
        when 'R' then 5  // Blue
        when 'V' then 3  // Green
        else 0
      end                    as StatusCriticality,
      
      // Message
      message_type           as MessageType,
      message                as Message,
      field_name             as FieldName,
      
      // Admin
      last_changed_by        as LastChangedBy,
      last_changed_at        as LastChangedAt,
      local_last_changed_at  as LocalLastChangedAt,
      
      // Association
      _Job
}
