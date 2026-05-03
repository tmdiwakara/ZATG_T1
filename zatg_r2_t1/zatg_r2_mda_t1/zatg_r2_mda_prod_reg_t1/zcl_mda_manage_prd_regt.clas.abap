class ZCL_MDA_MANAGE_PRD_REGT definition
  public
  final
  create public .

*  CREATE PRIVATE.
*    PROTECTED SECTION.
*
*    PRIVATE SECTION.
*    CLASS-DATA go_instance TYPE REF TO zcl_mda_manage_prd_regt.
public section.

  constants GC_VALIDATE type ZCA_ENHID value 'VALIDATE' ##NO_TEXT.
  constants GC_RICEF type ZCA_ENHID value 'MDA-E-E0012A' ##NO_TEXT.
  constants GC_AUART type ZCA_ENHID value 'AUART' ##NO_TEXT.
  constants GC_VKORG type ZCA_ENHID value 'VKORG' ##NO_TEXT.
  constants GC_SPART type ZCA_ENHID value 'SPART' ##NO_TEXT.
  constants GC_VTWEG type ZCA_ENHID value 'VTWEG' ##NO_TEXT.
  class-data GV_FLAG type ABAP_BOOLEAN .
  class-data GT_MESSAGE type TDT_BD_SLS_MESSAGE .
  constants:
    gc_z2 TYPE c LENGTH 2 value 'Z2' ##NO_TEXT.
  constants:
    gc_z4 TYPE c LENGTH 2 value 'Z4' ##NO_TEXT.
  constants:
    gc_z5 TYPE c LENGTH 2 value 'Z5' ##NO_TEXT.
  constants:
    gc_z3 TYPE c LENGTH 2 value 'Z3' ##NO_TEXT.
  constants:
    gc_z1 TYPE c LENGTH 2 value 'Z1' ##NO_TEXT.

  class-methods GET_INS
    returning
      value(RO_INS) type ref to ZCL_MDA_MANAGE_PRD_REGT .
  methods VALIDATE_ITEM
    importing
      !IS_SALESDOCUMENT type TDS_BD_SLS_HEAD
      !IS_SALESDOCUMENTITEM type TDT_BD_SLS_ITEM
      !IS_SALESDOCUMENTPARTNERS type TDT_BD_SLS_PARTNER
    changing
      !CT_MESSAGES type TDT_BD_SLS_MESSAGE .
protected section.
private section.

  class-data GO_INS type ref to ZCL_MDA_MANAGE_PRD_REGT .
ENDCLASS.



CLASS ZCL_MDA_MANAGE_PRD_REGT IMPLEMENTATION.


  METHOD validate_item.
*&---------------------------------------------------------------------*
*& Class ZCL_MDA_MANAGE_PRD_REG                                        *
*&---------------------------------------------------------------------*
*& Title        :  Manage Prod Reg process for six GCC countries (R2)
*& Item Ref     :  MDA-E-E0012A
*& Date         :  23/10/2025
*& Author       :  Vignesh Jayabal / TM6703
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*


    DATA:lr_status      TYPE RANGE OF mmsta,
         lv_msg_text_z3 TYPE sd_message_text,
         lv_msg_text    TYPE sd_message_text,
         lv_msg_text_z1 TYPE sd_message_text.

    lr_status = VALUE #( ( sign = 'I' option = 'EQ' low = gc_z2 )
                        ( sign = 'I' option = 'EQ' low = gc_z4 )
                        ( sign = 'I' option = 'EQ' low = gc_z5 ) ).

***Validate Order Type from parameter Table
    SELECT *  FROM z_i_ca_parameter
      WHERE actioncode = @gc_validate
        AND ricefid    = @gc_ricef
        INTO TABLE @DATA(lt_const_table).
    IF sy-subrc EQ 0.
      ##NEEDED  READ TABLE lt_const_table WITH KEY propname1 = gc_vkorg propertyval1 = is_salesdocument-salesorganization
                                      propname2 = gc_vtweg propertyval2 = is_salesdocument-distributionchannel
                                      propname4 = gc_auart propertyval4 = is_salesdocument-salesdocumenttype
                   INTO DATA(ls_const).
      IF sy-subrc EQ 0.
        READ TABLE is_salesdocumentpartners INTO DATA(ls_partner) WITH KEY partnerfunction = 'WE'.
        IF sy-subrc EQ 0.
          SELECT b~country, b~countrytext FROM i_customer AS a INNER JOIN
                z_i_mda_address WITH PRIVILEGED ACCESS AS b ON a~addressid EQ b~addrnumber
                 WHERE a~customer EQ @ls_partner-customer AND a~addressid EQ b~addrnumber
                  INTO @DATA(ls_ctry) UP TO 1 ROWS.
          ENDSELECT.
          IF sy-subrc NE 0.
            CLEAR ls_ctry.
          ENDIF.
        ENDIF.

        DATA(lv_date) = cl_abap_context_info=>get_system_date( ).

        IF is_salesdocumentitem IS NOT INITIAL.
          SELECT * FROM z_i_mda_prodreg
            FOR ALL ENTRIES IN @is_salesdocumentitem
            WHERE material EQ @is_salesdocumentitem-material
            INTO TABLE @DATA(lt_valid).
          IF sy-subrc NE 0.
            CLEAR lt_valid.
          ENDIF.

          SELECT * FROM z_i_mda_prodreg_status
            WHERE regstatus IS NOT INITIAL INTO TABLE @DATA(lt_status).
          IF sy-subrc NE 0.
            CLEAR lt_status.
          ENDIF.

          LOOP AT is_salesdocumentitem ASSIGNING FIELD-SYMBOL(<lf_item>).
            READ TABLE lt_valid INTO DATA(ls_valid) WITH KEY material = <lf_item>-material.
            IF sy-subrc EQ 0.
              lv_msg_text_z3 = TEXT-001.
              REPLACE ALL OCCURRENCES OF '&1' IN lv_msg_text_z3 WITH <lf_item>-material.
              REPLACE ALL OCCURRENCES OF '&2' IN lv_msg_text_z3 WITH ls_ctry-countrytext.
              lv_msg_text_z1 = TEXT-002.
              REPLACE ALL OCCURRENCES OF '&1' IN lv_msg_text_z1 WITH <lf_item>-material.
              REPLACE ALL OCCURRENCES OF '&2' IN lv_msg_text_z1 WITH ls_ctry-countrytext.
              REPLACE ALL OCCURRENCES OF '&3' IN lv_msg_text_z1 WITH ls_valid-aedmdate.
              CASE ls_ctry-country.
                WHEN 'AE'.
                  IF ls_valid-aedm EQ gc_z3.
                    ct_messages = VALUE #( ( messagetype = 'E'
                    messagetext = lv_msg_text_z3 ) ).
                  ELSEIF ls_valid-aedm EQ gc_z1 AND ls_valid-aedmdate LT lv_date.
                    ct_messages = VALUE #( ( messagetype = 'E'
                    messagetext = lv_msg_text_z1 ) ).
                  ELSEIF ls_valid-aedm IN lr_status.
                    READ TABLE lt_status INTO DATA(ls_status) WITH KEY regstatus = ls_valid-aedm.
                    IF sy-subrc EQ 0.
                      lv_msg_text = TEXT-003.
                      REPLACE ALL OCCURRENCES OF '&1' IN lv_msg_text WITH <lf_item>-material.
                      REPLACE ALL OCCURRENCES OF '&2' IN lv_msg_text WITH ls_status-description.
                      REPLACE ALL OCCURRENCES OF '&3' IN lv_msg_text WITH ls_ctry-countrytext.
                      ct_messages = VALUE #( ( messagetype = 'W'
                         messagetext = lv_msg_text ) ).
                    ENDIF.
                  ENDIF.
                  IF ls_valid-aemoiat EQ gc_z3.
                    ct_messages = VALUE #( ( messagetype = 'E'
                     messagetext = lv_msg_text_z3 ) ).
                  ELSEIF ls_valid-aemoiat EQ gc_z1 AND ls_valid-aemoiatdate LT lv_date.
                    ct_messages = VALUE #( ( messagetype = 'E'
                      messagetext = lv_msg_text_z1 ) ).
                  ELSEIF ls_valid-aemoiat IN lr_status.
                    READ TABLE lt_status INTO ls_status WITH KEY regstatus = ls_valid-aemoiat.
                    IF sy-subrc EQ 0.
                      lv_msg_text = TEXT-003.
                      REPLACE ALL OCCURRENCES OF '&1' IN lv_msg_text WITH <lf_item>-material.
                      REPLACE ALL OCCURRENCES OF '&2' IN lv_msg_text WITH ls_status-description.
                      REPLACE ALL OCCURRENCES OF '&3' IN lv_msg_text WITH ls_ctry-countrytext.
                      ct_messages = VALUE #( ( messagetype = 'W'
                           messagetext = lv_msg_text ) ).
                    ENDIF.
                  ENDIF.
                WHEN 'BH'.
                  IF ls_valid-bhmoh EQ gc_z3.
                    ct_messages = VALUE #( ( messagetype = 'E'
                     messagetext = lv_msg_text_z3 ) ).
                  ELSEIF ls_valid-bhmoh EQ gc_z1 AND ls_valid-bhmohdate LT lv_date.
                    ct_messages = VALUE #( ( messagetype = 'E'
                      messagetext = lv_msg_text_z1 ) ).
                  ELSEIF ls_valid-bhmoh IN lr_status.
                    READ TABLE lt_status INTO ls_status WITH KEY regstatus = ls_valid-bhmoh.
                    IF sy-subrc EQ 0.
                      lv_msg_text = TEXT-003.
                      REPLACE ALL OCCURRENCES OF '&1' IN lv_msg_text WITH <lf_item>-material.
                      REPLACE ALL OCCURRENCES OF '&2' IN lv_msg_text WITH ls_status-description.
                      REPLACE ALL OCCURRENCES OF '&3' IN lv_msg_text WITH ls_ctry-countrytext.
                      ct_messages = VALUE #( ( messagetype = 'W'
                           messagetext = lv_msg_text ) ).
                    ENDIF.
                  ENDIF.
                WHEN 'KW'.
                  IF ls_valid-kwmoh EQ gc_z3.
                    ct_messages = VALUE #( ( messagetype = 'E'
                     messagetext = lv_msg_text_z3 ) ).
                  ELSEIF ls_valid-kwmoh EQ gc_z1 AND ls_valid-kwmohdate LT lv_date.
                    ct_messages = VALUE #( ( messagetype = 'E'
                      messagetext = lv_msg_text_z1 ) ).
                  ELSEIF ls_valid-kwmoh IN lr_status.
                    READ TABLE lt_status INTO ls_status WITH KEY regstatus = ls_valid-kwmoh.
                    IF sy-subrc EQ 0.
                      lv_msg_text = TEXT-003.
                      REPLACE ALL OCCURRENCES OF '&1' IN lv_msg_text WITH <lf_item>-material.
                      REPLACE ALL OCCURRENCES OF '&2' IN lv_msg_text WITH ls_status-description.
                      REPLACE ALL OCCURRENCES OF '&3' IN lv_msg_text WITH ls_ctry-countrytext.
                      ct_messages = VALUE #( ( messagetype = 'W'
                           messagetext = lv_msg_text ) ).
                    ENDIF.
                  ENDIF.
                  IF ls_valid-kwpai EQ gc_z3.
                    ct_messages = VALUE #( ( messagetype = 'E'
                     messagetext = lv_msg_text_z3 ) ).
                  ELSEIF ls_valid-kwpai EQ gc_z1 AND ls_valid-kwpaidate LT lv_date.
                    ct_messages = VALUE #( ( messagetype = 'E'
                      messagetext = lv_msg_text_z1 ) ).
                  ELSEIF ls_valid-kwpai IN lr_status.
                    READ TABLE lt_status INTO ls_status WITH KEY regstatus = ls_valid-kwpai.
                    IF sy-subrc EQ 0.
                      lv_msg_text = TEXT-003.
                      REPLACE ALL OCCURRENCES OF '&1' IN lv_msg_text WITH <lf_item>-material.
                      REPLACE ALL OCCURRENCES OF '&2' IN lv_msg_text WITH ls_status-description.
                      REPLACE ALL OCCURRENCES OF '&3' IN lv_msg_text WITH ls_ctry-countrytext.
                      ct_messages = VALUE #( ( messagetype = 'W'
                           messagetext = lv_msg_text ) ).
                    ENDIF.
                  ENDIF.
                WHEN 'OM'.
                  IF ls_valid-ommqc EQ gc_z3.
                    ct_messages = VALUE #( ( messagetype = 'E'
                     messagetext = lv_msg_text_z3 ) ).
                  ELSEIF ls_valid-ommqc EQ gc_z1 AND ls_valid-ommqcdate LT lv_date.
                    ct_messages = VALUE #( ( messagetype = 'E'
                      messagetext = lv_msg_text_z1 ) ).
                  ELSEIF ls_valid-ommqc IN lr_status.
                    READ TABLE lt_status INTO ls_status WITH KEY regstatus = ls_valid-ommqc.
                    IF sy-subrc EQ 0.
                      lv_msg_text = TEXT-003.
                      REPLACE ALL OCCURRENCES OF '&1' IN lv_msg_text WITH <lf_item>-material.
                      REPLACE ALL OCCURRENCES OF '&2' IN lv_msg_text WITH ls_status-description.
                      REPLACE ALL OCCURRENCES OF '&3' IN lv_msg_text WITH ls_ctry-countrytext.
                      ct_messages = VALUE #( ( messagetype = 'W'
                           messagetext = lv_msg_text ) ).
                    ENDIF.
                  ENDIF.
                WHEN 'QA'.
                  IF ls_valid-qaqos EQ gc_z3.
                    ct_messages = VALUE #( ( messagetype = 'E'
                     messagetext = lv_msg_text_z3 ) ).
                  ELSEIF ls_valid-qaqos EQ gc_z1 AND ls_valid-qaqosdate LT lv_date.
                    ct_messages = VALUE #( ( messagetype = 'E'
                      messagetext = lv_msg_text_z1 ) ).
                  ELSEIF ls_valid-qaqos IN lr_status.
                    READ TABLE lt_status INTO ls_status WITH KEY regstatus = ls_valid-qaqos.
                    IF sy-subrc EQ 0.
                      lv_msg_text = TEXT-003.
                      REPLACE ALL OCCURRENCES OF '&1' IN lv_msg_text WITH <lf_item>-material.
                      REPLACE ALL OCCURRENCES OF '&2' IN lv_msg_text WITH ls_status-description.
                      REPLACE ALL OCCURRENCES OF '&3' IN lv_msg_text WITH ls_ctry-countrytext.
                      ct_messages = VALUE #( ( messagetype = 'W'
                           messagetext = lv_msg_text ) ).
                    ENDIF.
                  ENDIF.
                WHEN 'SA'.
                  IF ls_valid-sagso EQ gc_z3.
                    ct_messages = VALUE #( ( messagetype = 'E'
                     messagetext = lv_msg_text_z3 ) ).
                  ELSEIF ls_valid-sagso EQ gc_z1 AND ls_valid-sagsodate LT lv_date.
                    ct_messages = VALUE #( ( messagetype = 'E'
                      messagetext = lv_msg_text_z1 ) ).
                  ELSEIF ls_valid-sagso IN lr_status.
                    READ TABLE lt_status INTO ls_status WITH KEY regstatus = ls_valid-sagso.
                    IF sy-subrc EQ 0.
                      lv_msg_text = TEXT-003.
                      REPLACE ALL OCCURRENCES OF '&1' IN lv_msg_text WITH <lf_item>-material.
                      REPLACE ALL OCCURRENCES OF '&2' IN lv_msg_text WITH ls_status-description.
                      REPLACE ALL OCCURRENCES OF '&3' IN lv_msg_text WITH ls_ctry-countrytext.
                      ct_messages = VALUE #( ( messagetype = 'W'
                           messagetext = lv_msg_text ) ).
                    ENDIF.
                  ENDIF.
                  IF ls_valid-sasaber EQ gc_z3.
                    ct_messages = VALUE #( ( messagetype = 'E'
                     messagetext = lv_msg_text_z3 ) ).
                  ELSEIF ls_valid-sasaber EQ gc_z1 AND ls_valid-sasaberdate LT lv_date.
                    ct_messages = VALUE #( ( messagetype = 'E'
                      messagetext = lv_msg_text_z1 ) ).
                  ELSEIF ls_valid-sasaber IN lr_status.
                    READ TABLE lt_status INTO ls_status WITH KEY regstatus = ls_valid-sasaber.
                    IF sy-subrc EQ 0.
                      lv_msg_text = TEXT-003.
                      REPLACE ALL OCCURRENCES OF '&1' IN lv_msg_text WITH <lf_item>-material.
                      REPLACE ALL OCCURRENCES OF '&2' IN lv_msg_text WITH ls_status-description.
                      REPLACE ALL OCCURRENCES OF '&3' IN lv_msg_text WITH ls_ctry-countrytext.
                      ct_messages = VALUE #( ( messagetype = 'W'
                           messagetext = lv_msg_text ) ).
                    ENDIF.
                  ENDIF.
                  IF ls_valid-sasfda EQ gc_z3.
                    ct_messages = VALUE #( ( messagetype = 'E'
                     messagetext = lv_msg_text_z3 ) ).
                  ELSEIF ls_valid-sasfda EQ gc_z1 AND ls_valid-sasfdadate LT lv_date.
                    ct_messages = VALUE #( ( messagetype = 'E'
                      messagetext = lv_msg_text_z1 ) ).
                  ELSEIF ls_valid-sasfda IN lr_status.
                    READ TABLE lt_status INTO ls_status WITH KEY regstatus = ls_valid-sasfda.
                    IF sy-subrc EQ 0.
                      lv_msg_text = TEXT-003.
                      REPLACE ALL OCCURRENCES OF '&1' IN lv_msg_text WITH <lf_item>-material.
                      REPLACE ALL OCCURRENCES OF '&2' IN lv_msg_text WITH ls_status-description.
                      REPLACE ALL OCCURRENCES OF '&3' IN lv_msg_text WITH ls_ctry-countrytext.
                      ct_messages = VALUE #( ( messagetype = 'W'
                           messagetext = lv_msg_text ) ).
                    ENDIF.
                  ENDIF.
              ENDCASE.
            ENDIF.
          ENDLOOP.
        ENDIF.
      ENDIF.
    ENDIF.


    IF line_exists( ct_messages[ messagetype = 'W' ] ).
      gv_flag = 'X'.
      gt_message = ct_messages.
    ENDIF.

  ENDMETHOD.


  METHOD GET_INS.
*&---------------------------------------------------------------------*
*& Class ZCL_MDA_MANAGE_PRD_REG                                        *
*&---------------------------------------------------------------------*
*& Title        :  Manage Prod Reg process for six GCC countries (R2)
*& Item Ref     :  MDA-E-E0012A
*& Date         :  23/10/2025
*& Author       :  Vignesh Jayabal / TM6703
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*
    IF go_ins IS NOT BOUND.
      go_ins = NEW zcl_mda_manage_prd_regt( ).
    ENDIF.
    ro_ins = go_ins.
  ENDMETHOD.
ENDCLASS.
