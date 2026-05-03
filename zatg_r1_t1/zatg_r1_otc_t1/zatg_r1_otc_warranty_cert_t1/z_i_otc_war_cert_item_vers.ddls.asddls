@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for warranty version items'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{dataClass: #TRANSACTIONAL,serviceQuality: #X,sizeCategory: #S}
define view entity Z_I_OTC_WAR_CERT_ITEM_VERS as select from Z_R_OTC_WAR_CERT_ITEM

association to I_DeliveryDocumentItem as _deliItem on $projection.DelNo = _deliItem.DeliveryDocument and $projection.DelItemNo = _deliItem.DeliveryDocumentItem
association to parent Z_R_OTC_WAR_CERT_VERS as _Head on $projection.WcertNo = _Head.WcertNo and $projection.Version = _Head.Version
{
    key WcertNo,
    key Version,
    key DelNo,
    key Item,
    Version as Version_2,
    DelNo as DelNo_2,
    max(DelItemNo) as DelItemNo,
    max(WarrantyType) as WarrantyType,
    max(WarrantyMonths) as WarrantyMonths,
    max(WarrantySdate) as WarrantySdate,
    max(WarrantyEdate) as WarrantyEdate,    
    _deliItem,
    _Head
}
group by WcertNo,Version,DelNo,Item
