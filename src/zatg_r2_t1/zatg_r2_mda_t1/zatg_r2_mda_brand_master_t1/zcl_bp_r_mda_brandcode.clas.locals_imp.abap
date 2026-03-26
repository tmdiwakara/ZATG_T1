CLASS lhc_Z_R_MDA_BrandCode DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Z_R_MDA_BrandCode RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE Z_R_MDA_BrandCode.

    METHODS read FOR READ
      IMPORTING keys FOR READ Z_R_MDA_BrandCode RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK Z_R_MDA_BrandCode.

    METHODS get_message_text
      IMPORTING is_message        TYPE zcl_bp_r_mda_brandcode=>gty_message_s
                iv_v1             TYPE string OPTIONAL
      RETURNING VALUE(rv_message) TYPE String.


ENDCLASS.

CLASS lhc_Z_R_MDA_BrandCode IMPLEMENTATION.

  METHOD get_global_authorizations.
    DATA(lv_i) = 0.
  ENDMETHOD.

  METHOD get_message_text.
    "ro_message = new_message( id = is_message-msgid number = is_message-msgno severity = is_message-severity v1 = iv_v1 ).
    MESSAGE ID is_message-msgid TYPE is_message-severity NUMBER is_message-msgno
         WITH iv_v1  INTO rv_message.
  ENDMETHOD.

  " Create/Update Brand Code
  METHOD create.
    DATA ls_brand TYPE zcl_bp_r_mda_brandcode=>gty_brand_s.
    DATA lv_errrorsfound TYPE abap_bool VALUE space.
    DATA lv_msgtext TYPE string.
    DATA lv_paramstatus TYPE string.


    LOOP AT entities ASSIGNING FIELD-SYMBOL(<lf_brandrecieved>).
      " if <lf_brandrecieved>-%cid = '2'.
*      reported-z_r_mda_brandcode = VALUE #( ( %cid = <lf_brandrecieved>-%cid %key = <lf_brandrecieved>-%key %msg = new_message_with_text( text = 'error' ) ) ) .
*      failed-z_r_mda_brandcode = VALUE #( BASE  failed-z_r_mda_brandcode ( %cid = <lf_brandrecieved>-%cid %key = <lf_brandrecieved>-%key %fail-cause = if_abap_behv=>cause-unspecific  )  ).
      " ENDIF.
      IF <lf_brandrecieved>-%control-ChangeType = if_abap_behv=>mk-on.
        " validate ChangeType
        IF <lf_brandrecieved>-ChangeType <> zcl_atg_mdm_constants=>gc_i0044_changetype_add
        AND <lf_brandrecieved>-ChangeType <> zcl_atg_mdm_constants=>gc_i0044_changetype_upd.

          mapped-z_r_mda_brandcode = VALUE #( BASE mapped-z_r_mda_brandcode
             ( %cid      = <lf_brandrecieved>-%cid
               "%key      = <lf_brandrecieved>-%key
               %key-BrandCode = <lf_brandrecieved>-BrandCode
               %key-BrandDesc = <lf_brandrecieved>-BrandDesc
               %key-ChangeType = <lf_brandrecieved>-ChangeType
               %key-StatusId = zcl_atg_mdm_constants=>gc_i0044_status_400
               %key-Status = get_message_text( zcl_atg_mdm_constants=>gc_i0044_changetype_invalid )

              ) ).
          lv_errrorsfound = abap_true.
          CONTINUE.
          "reported-z_r_mda_brandcode = VALUE #( ( %element-%field-ChangeType = '1'   %cid = <lf_brandrecieved>-%cid %key = <lf_brandrecieved>-%key %msg = get_message_obj( zcl_atg_mdm_constants=>gc_i0044_changetype_invalid ) ) ) .
          "failed-z_r_mda_brandcode = VALUE #( ( %cid = <lf_brandrecieved>-%cid %key = <lf_brandrecieved>-%key %fail-cause = if_abap_behv=>cause-unspecific  )  ).
        ELSE.

        ENDIF.

        "BrandCode required in update case
        IF <lf_brandrecieved>-ChangeType = zcl_atg_mdm_constants=>gc_i0044_changetype_upd AND <lf_brandrecieved>-%control-BrandCode = if_abap_behv=>mk-off.
          mapped-z_r_mda_brandcode = VALUE #( BASE mapped-z_r_mda_brandcode
           ( %cid      = <lf_brandrecieved>-%cid
             "%key      = <lf_brandrecieved>-%key
             %key-BrandCode = <lf_brandrecieved>-BrandCode
             %key-BrandDesc = <lf_brandrecieved>-BrandDesc
             %key-ChangeType = <lf_brandrecieved>-ChangeType
             %key-StatusId = zcl_atg_mdm_constants=>gc_i0044_status_400
             %key-Status = get_message_text( zcl_atg_mdm_constants=>gc_i0044_attr_code_missing )

            ) ).
          lv_errrorsfound = abap_true.
          CONTINUE.
        ENDIF.

        "BrandDesc is required
        IF <lf_brandrecieved>-%control-BrandDesc = if_abap_behv=>mk-off.
          mapped-z_r_mda_brandcode = VALUE #( BASE mapped-z_r_mda_brandcode
           ( %cid      = <lf_brandrecieved>-%cid
             "%key      = <lf_brandrecieved>-%key
             %key-BrandCode = <lf_brandrecieved>-BrandCode
             %key-BrandDesc = <lf_brandrecieved>-BrandDesc
             %key-ChangeType = <lf_brandrecieved>-ChangeType
             %key-StatusId = zcl_atg_mdm_constants=>gc_i0044_status_400
             %key-Status = get_message_text( zcl_atg_mdm_constants=>gc_i0044_attr_desc_missing )

            ) ).
          lv_errrorsfound = abap_true.
          CONTINUE.
        ENDIF.
      ELSE.
        " ChangeType Field Required
        mapped-z_r_mda_brandcode = VALUE #( BASE mapped-z_r_mda_brandcode
           ( %cid      = <lf_brandrecieved>-%cid
             "%key      = <lf_brandrecieved>-%key
             %key-BrandCode = <lf_brandrecieved>-BrandCode
             %key-BrandDesc = <lf_brandrecieved>-BrandDesc
             %key-ChangeType = <lf_brandrecieved>-ChangeType
             %key-StatusId = zcl_atg_mdm_constants=>gc_i0044_status_400
             %key-Status = get_message_text( zcl_atg_mdm_constants=>gc_i0044_attr_type_missing )

            ) ).
        lv_errrorsfound = abap_true.
        CONTINUE.
      ENDIF.
      "Bug-Fix 2025-05-05 commented
*      "Check Code and Description Exist in DB using EML
*      IF <lf_brandrecieved>-ChangeType = zcl_atg_mdm_constants=>gc_i0044_changetype_upd.
*        READ ENTITIES OF Z_R_MDA_BrandCode IN LOCAL MODE
*        ENTITY Z_R_MDA_BrandCode
*        FROM VALUE #( ( %key = CORRESPONDING #( <lf_brandrecieved>-%key EXCEPT ChangeType   ) ) )
*        RESULT DATA(lt_result)
*        FAILED DATA(ls_failed).
*
*        IF ls_failed-z_r_mda_brandcode IS NOT INITIAL.
*          " Provided Code and Description is unique
*        ENDIF.
**
*        IF lt_result IS NOT INITIAL.
*          " Provided Code and Description is not unique
*          mapped-z_r_mda_brandcode = VALUE #( BASE mapped-z_r_mda_brandcode
*               ( %cid      = <lf_brandrecieved>-%cid
*                 "%key      = <lf_brandrecieved>-%key
*                 %key-BrandCode = <lf_brandrecieved>-BrandCode
*                 %key-BrandDesc = <lf_brandrecieved>-BrandDesc
*                 %key-ChangeType = <lf_brandrecieved>-ChangeType
*                 %key-StatusId = zcl_atg_mdm_constants=>gc_i0044_status_400
*                 %key-Status =  get_message_text( zcl_atg_mdm_constants=>gc_i0044_entry_exists )
*
*                ) ).
*          lv_errrorsfound = abap_true.
*          CONTINUE.
*        ENDIF.
*
*      ENDIF.
      "Check if Brand Description Exist in DB
      DATA(lv_existing_code) = zcl_brandcodeprocessing_t2=>find_brandbydesc( <lf_brandrecieved>-BrandDesc ).
      IF lv_existing_code IS NOT INITIAL.

*          DATA(ls_cre_brandexist_msg) = zcl_atg_mdm_constants=>gc_i0044_entry_exists.
*          MESSAGE ID ls_cre_brandexist_msg-msgid TYPE ls_cre_brandexist_msg-severity NUMBER ls_cre_brandexist_msg-msgno
*          INTO lv_msgtext.
        mapped-z_r_mda_brandcode = VALUE #( BASE mapped-z_r_mda_brandcode
              ( %cid      = <lf_brandrecieved>-%cid
                "%key      = <lf_brandrecieved>-%key
                %key-BrandCode = lv_existing_code
                %key-BrandDesc = <lf_brandrecieved>-BrandDesc
                %key-ChangeType = <lf_brandrecieved>-ChangeType
                %key-StatusId = zcl_atg_mdm_constants=>gc_i0044_status_400
                %key-Status = get_message_text( zcl_atg_mdm_constants=>gc_i0044_entry_exists )

               ) ).
        lv_errrorsfound = abap_true.
        CONTINUE.
        "reported-z_r_mda_brandcode = VALUE #( (  %key = ls_entity-%key %msg = get_message_obj( is_message = zcl_atg_mdm_constants=>gc_i0044_entry_exists   ) ) ) .
        ""failed-z_r_mda_brandcode = VALUE #( ( %key = ls_entity-%key  )  ).

      ENDIF.

      "Validations are done. DB Update Section
      CLEAR ls_brand.
      ls_brand-brand_code = <lf_brandrecieved>-BrandCode.
      ls_brand-brand_desc = <lf_brandrecieved>-BrandDesc.
      "<lf_brandrecieved>-Status = 'Failed'.

      CASE <lf_brandrecieved>-ChangeType.
          "ChangeType = 'ADD'
        WHEN zcl_atg_mdm_constants=>gc_i0044_changetype_add.
          DATA(lv_next_number) = zcl_brandcodeprocessing_t2=>get_next_brndcode(  ).
          ls_brand-brand_code = lv_next_number.
          DATA(ls_cr_return) = zcl_brandcodeprocessing_t2=>create_brand( is_brand = ls_brand ).
          CASE ls_cr_return-status.
            WHEN 0."Create successfull
              "reported-z_r_mda_brandcode = VALUE #( ( %cid = <lf_brandrecieved>-%cid %key = <lf_brandrecieved>-%key %msg = get_message_obj( zcl_atg_mdm_constants=>gc_i0044_create_success ) ) ) .
*              DATA(ls_cre_success_msg) = zcl_atg_mdm_constants=>gc_i0044_create_success.
*              MESSAGE ID ls_cre_success_msg-msgid TYPE ls_cre_success_msg-severity NUMBER ls_cre_success_msg-msgno
*              INTO lv_msgtext.

              " fill the mapping structure. Include the new brand code created.
              mapped-z_r_mda_brandcode = VALUE #( BASE mapped-z_r_mda_brandcode
                ( %cid      = <lf_brandrecieved>-%cid
                  "%key      = <lf_brandrecieved>-%key
                  %key-BrandCode = lv_next_number
                  %key-BrandDesc = <lf_brandrecieved>-BrandDesc
                  %key-ChangeType = <lf_brandrecieved>-ChangeType
                  %key-StatusId = zcl_atg_mdm_constants=>gc_i0044_status_200
                  %key-Status = get_message_text( zcl_atg_mdm_constants=>gc_i0044_create_success )

                 ) ).

            WHEN 1.

            WHEN OTHERS.
              mapped-z_r_mda_brandcode = VALUE #( BASE mapped-z_r_mda_brandcode
                ( %cid      = <lf_brandrecieved>-%cid
                  "%key      = <lf_brandrecieved>-%key
                  %key-BrandCode = ''
                  %key-BrandDesc = <lf_brandrecieved>-BrandDesc
                  %key-ChangeType = <lf_brandrecieved>-ChangeType
                  %key-StatusId = zcl_atg_mdm_constants=>gc_i0044_status_200
                  %key-Status =  get_message_text( zcl_atg_mdm_constants=>gc_i0044_error_occured )

                 ) ).
          ENDCASE.

          "ChangeType = 'UPD'
        WHEN zcl_atg_mdm_constants=>gc_i0044_changetype_upd.
          DATA(ls_up_return) = zcl_brandcodeprocessing_t2=>update_brand( is_brand = ls_brand ).

          CASE ls_up_return-status.
            WHEN 0."Updte successfull

              mapped-z_r_mda_brandcode = VALUE #( BASE mapped-z_r_mda_brandcode
                ( %cid      = <lf_brandrecieved>-%cid
                  "%key      = <lf_brandrecieved>-%key
                  %key-BrandCode = <lf_brandrecieved>-BrandCode
                  %key-BrandDesc = <lf_brandrecieved>-BrandDesc
                  %key-ChangeType = <lf_brandrecieved>-ChangeType
                  %key-StatusId = zcl_atg_mdm_constants=>gc_i0044_status_200
                  %key-Status = get_message_text( zcl_atg_mdm_constants=>gc_i0044_update_success )

                 ) ).
            WHEN 2. "Brand code Not found

              mapped-z_r_mda_brandcode = VALUE #( BASE mapped-z_r_mda_brandcode
                ( %cid      = <lf_brandrecieved>-%cid
                  "%key      = <lf_brandrecieved>-%key
                  %key-BrandCode = <lf_brandrecieved>-BrandCode
                  %key-BrandDesc = <lf_brandrecieved>-BrandDesc
                  %key-ChangeType = <lf_brandrecieved>-ChangeType
                  %key-StatusId = zcl_atg_mdm_constants=>gc_i0044_status_400
                  %key-Status = get_message_text( zcl_atg_mdm_constants=>gc_i0044_entry_notfound )

                 ) ).
*              reported-z_r_mda_brandcode = VALUE #( ( %cid = <lf_brandrecieved>-%cid %key = <lf_brandrecieved>-%key %msg = get_message_obj( is_message = zcl_atg_mdm_constants=>gc_i0044_entry_notfound   ) ) ) .
*              failed-z_r_mda_brandcode = VALUE #( ( %cid = <lf_brandrecieved>-%cid %key = <lf_brandrecieved>-%key  )  ).

            WHEN OTHERS.

              mapped-z_r_mda_brandcode = VALUE #( BASE mapped-z_r_mda_brandcode
                ( %cid      = <lf_brandrecieved>-%cid
                  "%key      = <lf_brandrecieved>-%key
                  %key-BrandCode = <lf_brandrecieved>-BrandCode
                  %key-BrandDesc = <lf_brandrecieved>-BrandDesc
                  %key-ChangeType = <lf_brandrecieved>-ChangeType
                  %key-StatusId = zcl_atg_mdm_constants=>gc_i0044_status_200
                  %key-Status = get_message_text( zcl_atg_mdm_constants=>gc_i0044_error_occured )

                 ) ).

          ENDCASE.

*          WHEN OTHERS.
*            reported-z_r_mda_brandcode = VALUE #( ( %cid = <lf_brandrecieved>-%cid %key = <lf_brandrecieved>-%key %msg = get_message_obj( zcl_atg_mdm_constants=>gc_i0044_changetype_invalid ) ) ) .
*            failed-z_r_mda_brandcode = VALUE #( ( %cid = <lf_brandrecieved>-%cid %key = <lf_brandrecieved>-%key  )  ).

      ENDCASE.

    ENDLOOP.


  ENDMETHOD.

  METHOD read.

    DATA lt_brands TYPE zcl_bp_r_mda_brandcode=>gtt_brand.
    DATA lt_ran_brands TYPE zcl_bp_r_mda_brandcode=>gtt_brandcode.
    DATA ls_brand TYPE LINE OF zcl_bp_r_mda_brandcode=>gtt_brand.

    lt_brands = CORRESPONDING #( keys ).

    DATA(lt_result) = zcl_brandcodeprocessing_t2=>find_brandcodes( lt_brands ).
    CLEAR lt_ran_brands.
    lt_ran_brands = VALUE #( FOR lv_key IN lt_result ( low = CORRESPONDING #( lv_key ) option = 'EQ' sign = 'I' ) ).

    LOOP AT keys ASSIGNING FIELD-SYMBOL(<lf_key>) .
*    clear lt_brands.
*      lt_brands = VALUE #( ( low = <lf_key>-BrandCode option = 'EQ' sign = 'I' ) ).
      CLEAR ls_brand.
      ls_brand = CORRESPONDING #( <lf_key> ).
      IF lt_ran_brands IS INITIAL OR ls_brand NOT IN lt_ran_brands.
        APPEND VALUE #( %tky = <lf_key>-%tky %fail = VALUE #( cause = if_abap_behv=>cause-not_found ) ) TO  failed-z_r_mda_brandcode.
      ELSE.
        READ TABLE lt_result WITH TABLE KEY BrandCode = ls_brand-BrandCode BrandDesc = ls_brand-BrandDesc ChangeType = ls_brand-ChangeType Status = ls_brand-Status StatusId  = ls_brand-StatusId INTO DATA(ls_tabentry).
        APPEND VALUE #( %tky = <lf_key>-%tky BrandCode = ls_tabentry-BrandCode BrandDesc = ls_tabentry-BrandDesc  ) TO result.
      ENDIF.
      SORT result DESCENDING BY BrandCode BrandDesc ChangeType.
      DELETE ADJACENT DUPLICATES FROM result  COMPARING  BrandCode BrandDesc.

      "append VALUE #( %tky = <lf_key>-%tky %msg = new_message_with_text( text = 'not found' ) ) to  reported-z_r_mda_brandcode.

    ENDLOOP.

  ENDMETHOD.

  METHOD lock.

    DATA(lv_i) = 0.

  ENDMETHOD.

ENDCLASS.

CLASS lcl_z_r_mda_brandcode DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save REDEFINITION.


    METHODS adjust_numbers REDEFINITION.

ENDCLASS.

CLASS lcl_z_r_mda_brandcode IMPLEMENTATION.

  METHOD save.
    DATA(lv_i) = 0.
  ENDMETHOD.
*
*  METHOD cleanup.
*  ENDMETHOD.
*
*  METHOD cleanup_finalize.
*  ENDMETHOD.

  METHOD adjust_numbers.
    DATA(lv_i) = 0.
*    mapped-z_r_mda_brandcode =  VALUE #(
*    ( %pid               = '123456781234567'
*                        "%tmp      =  VALUE #( BrandCode = '9998' )
*                        BrandCode           = '9998' ) ).
  ENDMETHOD.

ENDCLASS.
