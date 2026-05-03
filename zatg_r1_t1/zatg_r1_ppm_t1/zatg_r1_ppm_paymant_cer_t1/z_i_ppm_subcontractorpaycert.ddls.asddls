/*-----------------------------------------------------------*
*CDS : CDS view for Latest Purchase Order Version -----------*
*------------------------------------------------------------*
*CDS Name : Z_I_PPM_PurchaseOrderVerLatest ------------------*
*CDS Description :CDS view for Latest Purchase Order Version *
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Sub Con Payment Cert'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_SubContractorPayCert
  as select from Z_R_PPM_PAYMENTCERTIFICATE
  //I_Product as Product
  //left outer join Z_R_PPM_PAYMENTCERTIFICATE       as PC    on 1 = 1
  association to parent Z_R_PPM_ProjectPOItem as _ProjectPOItem on  //$projection.PCNumber          = _ProjectPOItem.pcnumber
                                                                    $projection.Project    = _ProjectPOItem.Project
                                                                and $projection.WBSElement = _ProjectPOItem.WBSElement
                                                                and $projection.PO         = _ProjectPOItem.PO
                                                                and $projection.POItem     = _ProjectPOItem.POItem
  association to Z_R_PPM_PCSTATUS             as _StatusText    on  $projection.PCStatus = _StatusText.PcStatus
  
    association [1] to Z_C_PPM_UIExcludeCompanyCode    as _ExcludeCompanyCode on $projection.PO = _ExcludeCompanyCode.PurchaseOrder
  
{
  key PCNumber          as PCNumber,
  key Project,
  key WBSElement        as WBSElement,
  key PurchaseOrder     as PO,
  key PurchaseOrderItem as POItem,

      //  key cast ('0000000001' as zppmpcnumr )           as PCNumber,
      //  key cast ('AATI-0000005' as abap.char(24)) as Project,
      //  key cast ('AATI-0000005' as abap.char(24)) as WBSElement,
      //  key cast ('4500001598' as ebeln )            as PO,
      //  key cast ('00010' as ebelp)     as POItem,

      Supplier,
      PCText            as PCNotes,
      PCQc              as PCQC,
      //@ObjectModel.text.association: '_StatusText'

      PCStatus          as PCStatus,
      PCCrtd            as PCCreatedDate,
      PCCrntAppr        as PCCurrentApprover,
      PCLog             as PCLog,

      //enable pc change button or not
      case when PCStatus = '2'  then
      cast(' ' as abap_boolean )
      else
      cast('X' as abap_boolean )
      end               as IsEnabled,
      //      PC.Supplier,
      //      PC.PCText            as PCNotes,
      //      PC.PCQc              as PCQC,
      //      PC.PCStatus          as PCStatus,
      //      PC.PCCrtd            as PCCreatedDate,
      //
      //      case when PC.PCStatus = '3' or PC.PCStatus = '4'  or PC.PCStatus = '5' then
      //      cast(' ' as abap_boolean )
      //      else
      //      cast('X' as abap_boolean )
      //      end               as IsEnabled,


      _ProjectPOItem,
      _StatusText,
      _ExcludeCompanyCode

}
//where Product.Product = '000000000800000000'
