CLASS zcl_mda_apj_hr_mini_master DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
  INTERFACES if_apj_dt_exec_object .
  INTERFACES if_apj_rt_exec_object .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_MDA_APJ_HR_MINI_MASTER IMPLEMENTATION.


  METHOD if_apj_rt_exec_object~execute.

  DATA :  lo_hrminimaster TYPE REF TO ZCL_MDA_HRMINIMASTER.



*    CREATE OBJECT lo_hrminimaster.
*    lo_hrminimaster->PROCESS_VIA_APPL_JOB( ).




  ENDMETHOD.


  METHOD if_apj_dt_exec_object~get_parameters.

  ENDMETHOD.
ENDCLASS.
