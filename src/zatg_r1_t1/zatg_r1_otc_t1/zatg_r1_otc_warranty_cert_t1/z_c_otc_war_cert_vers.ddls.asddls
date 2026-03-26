@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for warranty cert version'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{dataClass: #TRANSACTIONAL,serviceQuality: #X,sizeCategory: #S}
define root view entity Z_C_OTC_WAR_CERT_VERS 
provider contract transactional_query
as projection on Z_R_OTC_WAR_CERT_VERS
{
    key WcertNo,
    key Version,
    GetVersion,
    WcertDate,
    ProjectName,
    Location,
    Consultant,
    MainContract,
    SubContract,
    OurRef,
    RequiredText,
    WarrantyType,
    WarrantySdate,
    WarrantyEdate,
    WarrantyMonths,
    AdditionalText,
    _DeliveryDocument,
    /* Associations */
    _item : redirected to composition child Z_C_OTC_WAR_CERT_ITEM_VERS
}
