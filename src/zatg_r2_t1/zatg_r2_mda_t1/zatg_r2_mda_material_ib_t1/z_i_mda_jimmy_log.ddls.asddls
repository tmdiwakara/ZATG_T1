@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for Jimmy log'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_I_MDA_JIMMY_LOG as select from ztmda_jimmy_log
{
//    key zguid as GUID,
    key zfile_id as FileName,
    key zline_id as LineNumber,
    key zcounter as Counter,
    zerror_desc as Message,
    zdate_time as RecordDate,
    zerror_code as ErrorCode,
    zmsg_type as MessageType,
    zsatnr as GenericMaterial,
    zmatnr as VariantMaterial,
    zdept_id as DepartmentID,
    zclass_id as ClassID,
    zsubclass_id as SubclassID,
    zativpn as VPN,
    zcolor_group as ColorGroup,
    zsize_group as SizeGroup,
    zcolor as ColorID,
    zsize as SizeID,
    zven_fabric as VendorFabric,
    zven_color as VendorColor,
    zitem_txt as ItemDescription,
    zbarcode as Barcode,
    zsupplier_site as ZsupplierSite,
    zseason_id as SeasonID,
    zphase_id as PhaseID,
    zticket_type as TicketTypeID
}
