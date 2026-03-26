@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Source List Create Materials'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_OTC_SOURCELISTMATNRPARAM
  with parameters
    @Consumption.valueHelpDefinition: [
        {
          entity: { name: 'I_Supplier', element: 'Supplier' }
        }
      ]
    @EndUserText.label: 'Supplier'
    @Environment.sql.passValue: true
    Supplier      :lifnr,

    @Consumption.valueHelpDefinition: [
       {
         entity: { name: 'I_PurchasingOrganization', element: 'PurchasingOrganization' }
       }
     ]
    @EndUserText.label: 'Purchasing Group'
    @Environment.sql.passValue: true
    PurchasingOrg :ekorg

  //    @EndUserText.label: 'From Date'
  //    FromDate      :datum,
  //
  //    @EndUserText.label: 'To Date'
  //    ToDate        :datum

  as select from Z_I_OTC_SOURCELISTMATERIAL
{
       @UI.lineItem: [{ position: 10 }]
  key  Product,

       @UI.selectionField: [{ position: 10 }]
       //      @UI.lineItem: [{ position: 20 }]
       @Consumption.filter.mandatory: true
       @Consumption.valueHelpDefinition: [{ entity: { name: 'I_Brand', element: 'Brand'} }]
  key  Brand,

       @UI.selectionField: [{ position: 20 }]
       //      @UI.lineItem: [{ position: 30 }]
       @Consumption.filter.mandatory: true
       //      @Consumption.valueHelpDefinition: [{ entity: { name: 'I_PLANTSTDVH', element: 'Plant'} }]
       @Consumption.valueHelpDefinition: [{ entity: { name: 'Z_I_OTC_REPLENI_DIGILOC_VH', element: 'Plant'} }]
  key  Plant,

       @UI.selectionField: [{ position: 40 }]
       //      @UI.lineItem: [{ position: 110 }]
       @EndUserText.label: 'Hirerarchy ID'
       @Consumption.filter.mandatory: true
       @Consumption.valueHelpDefinition: [{ entity: { name: 'Z_I_OTC_REPLENI_HIREID_VH', element: 'HierId'} }]
  key  HierId,

       @UI.selectionField: [{ position: 50 }]
       //      @UI.lineItem: [{ position: 90 }]
       @EndUserText.label: 'Hirerarchy Node 2'
       @Consumption.filter.mandatory: true
       @Consumption.valueHelpDefinition: [{ entity: { name: 'Z_I_OTC_REPLENI_HIRENODE2_VH', element: 'HierNode2'} }]
  key  HierNode2,

       @UI.selectionField: [{ position: 60 }]
       //      @UI.lineItem: [{ position: 100 }]
       @EndUserText.label: 'Hirerarchy Node 6'
       @Consumption.filter.mandatory: true
       @Consumption.valueHelpDefinition: [{ entity: { name: 'Z_I_OTC_REPLENI_HIRENODE6_VH', element: 'HierNode6'} }]
  key  HierNode6,

       @UI.selectionField: [{ position: 30 }]
       @UI.lineItem: [{ position: 40 }]
       @EndUserText.label: 'Supplying DC'
       @Consumption.valueHelpDefinition: [{ entity: { name: 'Z_I_OTC_REPLENI_SUPPLYDC_VH', element: 'SupplyingDC'} }]
       @ObjectModel.text.element: ['SupplyingName']
       @Consumption.filter.mandatory: true
  key  SupplyingDC                   as SupplyingDC,

       @UI.hidden: true
       SupplyingName,

       //      @UI.selectionField: [{ position: 40 }]
       //      @UI.lineItem: [{ position: 110 }]
       //      @EndUserText.label: 'Hirerarchy ID'
       //      @Consumption.filter.mandatory: true
       //      @Consumption.valueHelpDefinition: [{ entity: { name: 'Z_I_OTC_REPLENI_HIREID_VH', element: 'HierId'} }]
       //      HierId,
       //
       //      @UI.selectionField: [{ position: 50 }]
       //      @UI.lineItem: [{ position: 90 }]
       //      @EndUserText.label: 'Hirerarchy Node 2'
       //      @Consumption.filter.mandatory: true
       //      @Consumption.valueHelpDefinition: [{ entity: { name: 'Z_I_OTC_REPLENI_HIRENODE2_VH', element: 'HierNode2'} }]
       //      HierNode2,
       //
       //      @UI.selectionField: [{ position: 60 }]
       //      @UI.lineItem: [{ position: 100 }]
       //      @EndUserText.label: 'Hirerarchy Node 6'
       //      @Consumption.filter.mandatory: true
       //      @Consumption.valueHelpDefinition: [{ entity: { name: 'Z_I_OTC_REPLENI_HIRENODE6_VH', element: 'HierNode6'} }]
       //      HierNode6,

       @UI.lineItem: [{ position: 120 }]
       @EndUserText.label: 'Fixed Indicator'
       cast('' as abap.char( 1 ))    as FixedIndicator,

       @UI.lineItem: [{ position: 50 }]
       @EndUserText.label: 'Supplier'
       $parameters.Supplier          as SupplierName,

       @UI.lineItem: [{ position: 60 }]
       @EndUserText.label: 'Purchasing Organization'
       $parameters.PurchasingOrg     as PurchasingOrganization,

       @UI.lineItem: [{ position: 70 }]
       @EndUserText.label: 'From Date'
       $session.system_date          as FromDateVal,
       //      $parameters.FromDate      as FromDateVal,

       @UI.lineItem: [{ position: 80 }]
       @EndUserText.label: 'To Date'
       cast('99991231' as abap.dats) as ToDateVal
       //      $parameters.ToDate        as ToDateVal
}
