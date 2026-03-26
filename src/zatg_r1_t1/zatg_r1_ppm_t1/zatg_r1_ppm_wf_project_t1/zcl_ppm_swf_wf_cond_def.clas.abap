class ZCL_PPM_SWF_WF_COND_DEF definition
  public
  final
  create public .

public section.

  interfaces IF_BADI_INTERFACE .
  interfaces IF_SWF_FLEX_IFS_CONDITION_DEF .
  interfaces IF_SWF_FLEX_IFS_CONDITION_EVAL .

  class-methods GET_INSTANCE
    returning
      value(RO_INSTANCE) type ref to ZCL_PPM_SWF_WF_COND_DEF .
protected section.
private section.

  class-data GR_INSTANCE type ref to ZCL_PPM_SWF_WF_COND_DEF .
ENDCLASS.



CLASS ZCL_PPM_SWF_WF_COND_DEF IMPLEMENTATION.


  method GET_INSTANCE.
     IF gr_instance IS NOT BOUND.
      gr_instance =  NEW zcl_ppm_swf_wf_cond_def( ).
    ENDIF.

    ro_instance = gr_instance.
  endmethod.


  method IF_SWF_FLEX_IFS_CONDITION_DEF~GET_CONDITIONS.
    CONSTANTS: lc_wf_st    TYPE if_swf_flex_ifs_condition_def=>ty_condition_id VALUE 'Validate WF Start' ##NO_TEXT,
               lc_wf_step  TYPE if_swf_flex_ifs_condition_def=>ty_condition_id VALUE 'Validate WF Step' ##NO_TEXT.

   ct_condition = VALUE #(
     ( id      = lc_wf_st
       subject = 'Evaluate Workflow Strat'(001)
       type    = if_swf_flex_ifs_condition_def=>cs_condtype-start_step
     )
   ).

     INSERT VALUE #(
           id = lc_wf_step
           subject = 'Validate Workflow Step'(002)
           type    = if_swf_flex_ifs_condition_def=>cs_condtype-step
    ) INTO ct_condition INDEX 2.                      "#EC CI_INSERT_OK

   ct_parameter =  VALUE #(
     ( id        = lc_wf_step
       name      = TEXT-002
       shorttext = TEXT-002
       xsd_type  = if_swf_flex_ifs_condition_def=>cs_xstype-integer
       mandatory = abap_true
     )
   ).
  endmethod.


  method IF_SWF_FLEX_IFS_CONDITION_EVAL~EVALUATE_CONDITION.
    CONSTANTS: lc_bucket  TYPE if_swf_flex_ifs_condition_def=>ty_condition_id VALUE 'Bucket ID' ##NO_TEXT.

     cv_is_true = abap_false.

     IF iv_is_draft = abap_true.
      RAISE EXCEPTION TYPE cx_ble_runtime_error.
    ENDIF.
  endmethod.
ENDCLASS.
