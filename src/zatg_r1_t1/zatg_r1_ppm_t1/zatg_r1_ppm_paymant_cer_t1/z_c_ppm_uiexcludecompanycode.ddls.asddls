@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'UI Exclude Company Codes'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_C_PPM_UIExcludeCompanyCode
  as select from    I_PurchaseOrderAPI01 as PO
    left outer join zca_parameter on  PO.CompanyCode            = zca_parameter.property_val1
                                  and zca_parameter.ricef_id    = 'PPM-E0007'
                                  and zca_parameter.action_code = 'UI_EXCLUDE_COMPANY_CODE'

{
  key PO.PurchaseOrder as PurchaseOrder,

      case
        when zca_parameter.property_val1 is not null then cast( 'X' as abap_boolean )
        else cast( '' as abap_boolean )
      end              as IsHidden
}
