/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_salesorg_dub                -------------------------*
*CDS Description : Dubai Customs sales organization----------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Deepthi G (TM6701)   |  20250718     | DS4K902880                     --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Dubai Customs sales org'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_salesorg_dub
 as select from I_DeliveryDocument
 association [1..1] to Z_I_DUBAI_CUSCO  as _dubaicus on _dubaicus.SalesOrg = $projection.SalesOrganization
{
    key DeliveryDocument,
    SalesOrganization,
    _dubaicus.BrokerBc,
    _dubaicus.DebitCredit
}
