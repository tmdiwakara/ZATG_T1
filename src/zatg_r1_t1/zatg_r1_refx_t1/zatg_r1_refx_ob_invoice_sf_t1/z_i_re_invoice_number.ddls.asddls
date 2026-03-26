@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'REFX RE Interface for Invoice Number'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity z_i_re_invoice_number as select from z_i_REINVOICEHEADER_t2 as header
inner join z_i_REINVOICEitem_t2 as item on header.Invguid = item.Invguid
inner join z_i_REINVOICEcontract_t2 as contract on item.Objnr = contract.Objnr
inner join  z_i_REINVOICEopdoc_t2 as opdoc on header.Sfdocguid = opdoc.Docguid

{
    header.Invno as InvoiceNumber,
    header.Bukrs as CompanyCode,
    header.Derf as CreationDate,
    item.Refdocid as InvoiceId,
    item.Condtype as CondType,
    item.Blinedate as DueDate,
    item.Pstngdate as PostingDate,
    contract.Recnnr as Contract,
    opdoc.Spoolid as SpoolId
   
}
