@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for warranty version'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{dataClass: #TRANSACTIONAL,serviceQuality: #X,sizeCategory: #S}
define root view entity Z_R_OTC_WAR_CERT_VERS as select from Z_R_OTC_WAR_CERT_HEAD as Header inner join
Z_R_OTC_WAR_CERT_ITEM as Item on Header.WcertNo = Item.WcertNo and Header.Version = Item.Version and Header.DelNo = Item.DelNo
composition [1..*] of  Z_I_OTC_WAR_CERT_ITEM_VERS as _item

//association [1..*] to Z_R_OTC_WAR_CERT_HEAD as _WarrantyHeader on $projection.WcertNo = _WarrantyHeader.WcertNo and $projection.Version = _WarrantyHeader.Version
association [1..*] to Z_R_OTC_WAR_CERT_HEAD as _DeliveryDocument on 1 = 1

{
    key Header.WcertNo,
    key Header.Version,
    Header.Version as GetVersion,
    max(Header.WcertDate) as WcertDate,
    max(Header.ProjectName) as ProjectName,
    max(Header.Location) as Location,
    max(Header.Consultant) as Consultant,
    max(Header.MainContract) as MainContract,
    max(Header.SubContract) as SubContract,
    max(Header.OurRef) as OurRef,
    max(Header.RequiredText) as RequiredText,
    
    max(Item.WarrantyType) as WarrantyType,
    max(Item.WarrantySdate) as WarrantySdate,
    max(Item.WarrantyEdate) as WarrantyEdate,
    max(Item.WarrantyMonths) as WarrantyMonths,
    max(Header.AdditionalText) as AdditionalText,
    
    _DeliveryDocument,
    _item
}

group by Header.WcertNo,Header.Version
