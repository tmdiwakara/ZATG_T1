FUNCTION zfm_ptp_cond_cntrct_crte.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IT_GROUPS) TYPE  ZPTPCONDCONTRACTGROUP_TT
*"  EXPORTING
*"     VALUE(ET_RESULTS) TYPE  ZPTPCONDCONTRACTRESULT_TT
*"----------------------------------------------------------------------
  "----------------------------------------------------------------------

  " Local data declarations
  DATA: lo_handler TYPE REF TO zcl_ptp_condcontract_handler.

  " Get handler instance
  lo_handler = zcl_ptp_condcontract_handler=>get_instance( ).

  " Call handler to create contracts
  lo_handler->create_contracts_batch(
    EXPORTING it_groups  = it_groups
    IMPORTING et_results = et_results ).

ENDFUNCTION.
