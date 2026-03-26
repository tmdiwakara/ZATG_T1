@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Jimmy log'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_MDA_JIMMY_LOG 
provider contract transactional_query
as projection on Z_R_MDA_JIMMY_LOG
{
//    key GUID,
    key FileName,
    key LineNumber,
    key Counter,
    Message,
    RecordDate,
    ErrorCode,
    MessageType,
    GenericMaterial,
    VariantMaterial,
    DepartmentID,
    ClassID,
    SubclassID,
    VPN,
    ColorGroup,
    SizeGroup,
    ColorID,
    SizeID,
    VendorFabric,
    VendorColor,
    ItemDescription,
    Barcode,
    ZsupplierSite,
    SeasonID,
    PhaseID,
    TicketTypeID
}
