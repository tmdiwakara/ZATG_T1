/*&---------------------------------------------------------------------*
*& Basic View Z_I_MDA_HRMINIMASTERMAP                                   *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  18/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :  HR MiniManster Intergration basic view mapping table
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          */

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'HR MiniMater interface mapping'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MASTER
}
define view entity Z_I_MDA_HRMiniMasterMap 
  as select from Z_I_CA_MAPPING
{
   key  Businessobject,
        Boundaryappkey1 as FieldName,
        Boundaryappvalue1 as OracleValue,
        Sapvalue1 as SapValue
        
} where Boundaryapp    = 'ORACLE_HCM'
