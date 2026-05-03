/*&---------------------------------------------------------------------*
*& wrapperview   Z_I_MDA_EMPLOYEELINEMANAGER                            *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  18/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :  View for Line Manager of an Employee
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          *
*& 26/08/2025   Sharmaan F    DS4K904205  Defect 3-12221 IST 2         *
*&---------------------------------------------------------------------*/

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Employee Line CentralPerson'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

//-----------------Begin of -DS4K904205-------------------------
/*
define view entity Z_I_MDA_EmployeeLineManager
  as select from    Z_I_HCMObjectRelationship as Employee
    left outer join Z_I_HCMObjectRelationship as CentralPerson on  Employee.HCMRelatedObjectID          = CentralPerson.HCMObjectID
                                                         and CentralPerson.HCMObjectType                = 'CP'
                                                         and CentralPerson.HCMObjectRelshpSpecification = 'A'
                                                         and CentralPerson.HCMObjectRelationship        = '002'
{
  key Employee.HCMObjectID       as HCMPersonnelNumber,
  key CentralPerson.StartDate,
  key CentralPerson.EndDate,
      CentralPerson.HCMRelatedObjectID as HCMManagerPersonnelNumber

}
where
      Employee.HCMObjectType                = 'P'
  and Employee.HCMObjectRelshpSpecification = 'A'
  and Employee.HCMObjectRelationship        = '209' */
  
//-----------------End of -DS4K904205-------------------------
  
//-----------------Begin of +DS4K904205-------------------------
define view entity Z_I_MDA_EmployeeLineManager
  as select from    Z_I_HCMObjectRelationship as Employee

{
  key Employee.HCMObjectID        as HCMPersonnelNumber,
  key Employee.StartDate,
  key Employee.EndDate,
      Employee.HCMRelatedObjectID as HCMManagerPersonnelNumber

}
where
      Employee.HCMObjectType                = 'S'
  and Employee.HCMObjectRelshpSpecification = 'A'
  and Employee.HCMObjectRelationship        = '002'
  
//-----------------End of +DS4K904205-------------------------
