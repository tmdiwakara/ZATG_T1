@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Dubai CusCode information'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #B,
    sizeCategory: #M,
    dataClass: #MASTER
}
define view entity Z_I_DUBAI_CUSCO as select from zotc_dubai_cusco
{
    key ecom_bc as EcomBc,
    sales_org   as SalesOrg,
    delivery_type as DeliveryType,
    logist_bc as LogistBc,
    broker_bc as BrokerBc,
    export_co as ExportCo,
    brand as Brand,
    ecom_bname as EcomBname,
    debit_credit as DebitCredit
}
