@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for Outbound SO GAP'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #MIXED
@Metadata.allowExtensions: true

define root view entity Z_R_RET_OB_SO_GAP 
as select from Z_I_RET_OB_SO_GAP
{
            key Plant,
            key Material,
            key BillingDocument,
            key BillingItem,
            BillingDate,
            SoldToParty,
            Country,
            UnrestrictedStock,
            Currency,
            InvoicedQty,
            subtotal1,
            MovingPrice,
            TransitStock
}
