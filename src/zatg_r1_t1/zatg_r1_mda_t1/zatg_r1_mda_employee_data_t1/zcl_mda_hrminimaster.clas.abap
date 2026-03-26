class ZCL_MDA_HRMINIMASTER definition
  public
  final
  create public .

public section.

  types GTY_MINIMASTER type Z_R_MDA_HRMINIMASTER .
  types:
    gtt_minimaster TYPE TABLE OF gty_minimaster WITH KEY employeenumber .
  types:
    gtt_employeenumber TYPE TABLE OF z_r_mda_hrminimaster-employeenumber WITH KEY table_line .
  types:
    gtt_optional_fields TYPE TABLE OF zca_param_prpv1 WITH DEFAULT KEY .
  types:
    BEGIN OF gty_companycode,
             companycode TYPE i_companycode-companycode,
             country     TYPE i_companycode-country,
           END OF gty_companycode .
  types:
    BEGIN OF gty_param,
           cutoff_date       TYPE sydate,
           optional_fields   TYPE gtt_optional_fields,
           distribution_list TYPE c LENGTH 1215,
           sender_email      TYPE cl_bcs_mail_message=>ty_address,
         END OF gty_param .
  types:
    gtt_companycode TYPE TABLE OF gty_companycode WITH KEY companycode .
  types:
    BEGIN OF gty_communication,
             employeenumber TYPE z_r_mda_hrminimaster-employeenumber,
             userid         TYPE i_systemuser-userid,
             email          TYPE i_addressemailaddress_2-emailaddress,
           END OF gty_communication .
  types:
    gtt_communication TYPE TABLE OF gty_communication WITH KEY employeenumber .
  types:
    BEGIN OF gty_appl_log,
             employeenumber TYPE z_r_mda_hrminimaster-employeenumber,
             log            TYPE REF TO if_bali_log,
           END OF gty_appl_log .
  types:
    gtt_appl_log TYPE TABLE OF gty_appl_log WITH KEY employeenumber .
  types:
    gtt_mapping TYPE TABLE OF z_i_mda_hrminimastermap WITH KEY businessobject .

  data GS_PARAM type GTY_PARAM read-only .
  data GV_RECORD_LINES type I .
  data GV_DOB type SYDATE .

  class-methods GET_INSTANCE
    returning
      value(RO_INSTANCE) type ref to ZCL_MDA_HRMINIMASTER .
  methods DETERMINE_DATA_OPERATION
    importing
      !IT_DATA type GTT_MINIMASTER
    exporting
      !ET_TO_CREATE type GTT_MINIMASTER
      !ET_TO_UPDATE type GTT_MINIMASTER .
  methods CREATE_EMPLOYEE
    importing
      !IT_DATA type GTT_MINIMASTER .
  methods UPDATE_EMPLOYEE
    importing
      !IT_DATA type GTT_MINIMASTER .
  methods SAVE_APPL_LOG
    importing
      !IV_COMMIT type ABAP_BOOL optional .
  methods SEND_EMAIL
    importing
      !IV_COMMIT type ABAP_BOOL optional .
  methods ASSIGN_RELATIONSHIP
    importing
      !IV_MODE type C
      !IS_DATA type GTY_MINIMASTER
      !IV_ORGUNIT type ABAP_BOOL optional
      !IV_COSTCENTER type ABAP_BOOL optional
    exporting
      !EV_IS_OK type ABAP_BOOL
      !ES_RETURN type BAPIRET2 .
  PROTECTED SECTION.
private section.

  types:
    BEGIN OF gty_error_data,
      employee TYPE z_r_mda_hrminimaster-employeenumber,
      msgty    TYPE symsgty,
      msgid    TYPE symsgid,
      msgno    TYPE symsgno,
      message  TYPE string,
    END OF gty_error_data .
  types:
    gtt_error_data TYPE TABLE OF gty_error_data WITH NON-UNIQUE KEY employee .

  constants GC_APPL_LOG_OBJ type CL_BALI_HEADER_SETTER=>TY_OBJECT value 'ZMDA_HRMINIMASTER' ##NO_TEXT.
  constants:
    BEGIN OF gc_appl_log_subobj,
      create_employee TYPE cl_bali_header_setter=>ty_subobject VALUE 'CREATE_EMPL',
      update_employee TYPE cl_bali_header_setter=>ty_subobject VALUE 'UPDATE_EMPL',
    END OF gc_appl_log_subobj .
  constants:
    BEGIN OF gc_business_object,
      companycode TYPE z_i_mda_hrminimastermap-businessobject VALUE 'COMPANYCODE',
      costcenter  TYPE z_i_mda_hrminimastermap-businessobject VALUE 'COSTCENTER',
      status      TYPE z_i_mda_hrminimastermap-businessobject VALUE 'STATUS',
    END OF gc_business_object .
  constants:
    BEGIN OF gc_posrel_mode,
      insert TYPE c VALUE 'I',
      update TYPE c VALUE 'U',
    END OF gc_posrel_mode .
  class-data GO_INSTANCE type ref to ZCL_MDA_HRMINIMASTER .
  data GT_APPL_LOG type GTT_APPL_LOG .
  data:
    gt_mapping          TYPE TABLE OF z_i_mda_hrminimastermap .
  data GV_ORIG_JOININGDATE type SYDATE .

  methods ASSIGN_MANAGER
    importing
      !IV_EMPLOYEE type ZIF_MDA_WRAP_LINEMGR_ASSIGN=>GTY_LINEMGR-EMPLOYEE
      !IV_MANAGER type ZIF_MDA_WRAP_LINEMGR_ASSIGN=>GTY_LINEMGR-MANAGER
      !IV_COMMIT type ABAP_BOOLEAN
      !IV_DESTINATION type STRING
    exporting
      !EV_IS_OK type ABAP_BOOLEAN
      !ES_RETURN type ZIF_MDA_WRAP_LINEMGR_ASSIGN=>GTY_RETURN .
  methods PREPARE_INFOTYPE_CREATE
    importing
      !IS_DATA type GTY_MINIMASTER
    exporting
      !ET_PRELP type ZIF_MDA_WRAP_HIRE_EMPL=>ZIF_MDA_HCM_EMPL_INFOTYP_UTIL~GTT_PRELP .
  methods GET_DB_DATA
    importing
      !IT_EMPLOYEENUMBER type GTT_EMPLOYEENUMBER
      !IV_MINIMASTER type ABAP_BOOLEAN optional
      !IV_COMPANYCODE type ABAP_BOOLEAN optional
      !IV_COMMUNICATION type ABAP_BOOLEAN optional
    exporting
      !ET_MINIMASTER type GTT_MINIMASTER
      !ET_COMPANYCODE type GTT_COMPANYCODE
      !ET_COMMUNICATION type GTT_COMMUNICATION .
  methods WRITE_APPL_LOG
    importing
      !IV_SUBOBJECT type CL_BALI_HEADER_SETTER=>TY_SUBOBJECT
      !IV_EMPLOYEENUMBER type Z_R_MDA_HRMINIMASTER-EMPLOYEENUMBER
      !IT_RETURN type ZIF_MDA_HCM_EMPL_INFOTYP_UTIL=>GTT_HR_RETURN .
  methods CHECK_INPUT_ENTRY
    exporting
      !ES_RETURN type ZIF_MDA_HCM_EMPL_INFOTYP_UTIL=>GTY_HR_RETURN
    changing
      !CS_DATA type GTY_MINIMASTER .
  methods GET_MAPPING_DATA
    returning
      value(RT_DATA) type GTT_MAPPING .
  methods ASSIGN_MAPPING
    exporting
      !ES_RETURN type ZIF_MDA_HCM_EMPL_INFOTYP_UTIL=>GTY_HR_RETURN
    changing
      !CS_DATA type GTY_MINIMASTER .
  methods PREPARE_RELATIONSHIP
    importing
      !IV_MODE type C
      !IS_DATA type GTY_MINIMASTER
      !IV_ORGUNIT type ABAP_BOOL optional
      !IV_COSTCENTER type ABAP_BOOL optional
    exporting
      !ET_IPLOG type ZIF_MDA_WRAP_INS_INFOTYPE_DIR=>GTT_WPLOG .
  methods DELIMIT_RELATIONSHIP
    importing
      !IV_MODE type C
      !IV_DELIMIT_DATE type CL_ABAP_CONTEXT_INFO=>TY_SYSTEM_DATE
      !IV_HCM_OBID type Z_I_HCMOBJECTRELATIONSHIP-HCMOBJECTID
      !IV_ORGUNIT type ABAP_BOOL optional
      !IV_COSTCENTER type ABAP_BOOL optional
      !IV_MANAGER type ABAP_BOOL optional
    exporting
      !EV_IS_OK type ABAP_BOOL
      !EV_NO_REC type ABAP_BOOL
      !ES_RETURN type BAPIRET2 .
  methods DELETE_RELATIONSHIP
    importing
      !IV_HCM_OBID type Z_I_HCMOBJECTRELATIONSHIP-HCMOBJECTID
      !IV_ORGUNIT type ABAP_BOOL optional
      !IV_COSTCENTER type ABAP_BOOL optional
      !IV_MANAGER type ABAP_BOOL optional
    exporting
      !EV_IS_OK type ABAP_BOOL
      !EV_NO_REC type ABAP_BOOL
      !ES_RETURN type BAPIRET2 .
  methods GET_PARAM_DATA
    returning
      value(RS_DATA) type GTY_PARAM .
ENDCLASS.



CLASS ZCL_MDA_HRMINIMASTER IMPLEMENTATION.


  METHOD create_employee.
*&---------------------------------------------------------------------*
*& Method CREATE_EMPLOYEE                                              *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  17/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& Using a wrapper method for FM HR_PAD_HIRE_EMPLOYEE employee is created.
*& FM is called in a separate task to not affect current LUW and also
*& keeping the HR old and new framework separated.
*& Manager Maintain is performed using a wrapper method for SAP class
*& CL_HRBAS_PD_OBJECT
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          *
*&---------------------------------------------------------------------*

    "name of starting new task and RFC destination
    DATA(lv_new_task) = CONV string( 'ZHIRE_EMPL' ).
    DATA(lv_destination) = CONV string( 'NONE' ).

    LOOP AT it_data INTO DATA(ls_data).

      "check mandatory fields, assign mapping values
      check_input_entry(
        IMPORTING
          es_return = DATA(ls_hr_return)
        CHANGING
          cs_data  = ls_data
      ).

      "do not proceed if check input failed
      IF ls_hr_return-type = CONV sy-msgty( if_abap_behv_message=>severity-error ).
        write_appl_log(
                    iv_subobject      = gc_appl_log_subobj-create_employee
                    iv_employeenumber = ls_data-employeenumber
                    it_return         = VALUE #( ( ls_hr_return ) )
                  ).
        CLEAR ls_hr_return.
        CONTINUE.
      ENDIF.

      "prepare info types data
      prepare_infotype_create(
        EXPORTING
          is_data  = ls_data
        IMPORTING
          et_prelp = DATA(lt_prelp)
      ).

      "create employee
      zcl_mda_wrap_factory_hire_empl=>create_instance( )->create_employee(
        EXPORTING
          iv_employeenumber  = ls_data-employeenumber
          iv_hiringdate      = ls_data-joiningdate
          iv_actiontype      = zif_mda_hcm_empl_infotyp_util=>gc_hcm_action-hiring
          it_pnnnn           = lt_prelp
          iv_nocommit        = space
          iv_new_task        = lv_new_task
        IMPORTING
          et_return          = DATA(lt_hr_return)
          et_bapipakey       = DATA(lt_bapipakey)
          ev_is_ok           = DATA(lv_ok)
          et_modified_keys   = DATA(lt_modified_keys)
      ).

      "overwrite return message on successful creation of employee
      IF lv_ok = abap_true.
        CLEAR lt_hr_return.
        APPEND VALUE #( type       = if_abap_behv_message=>severity-success
                        id         = zcl_atg_mdm_constants=>gc_mda_msgid
                        number     = '029'
                        message_v1 = ls_data-employeenumber
                      ) TO lt_hr_return.
      ENDIF.

      "write to application log
      write_appl_log(
        iv_subobject      = gc_appl_log_subobj-create_employee
        iv_employeenumber = ls_data-employeenumber
        it_return         = CORRESPONDING #( lt_hr_return )
      ).

      IF lv_ok = abap_true.

        "create position for employee and assign relationship
        assign_relationship(
          EXPORTING
            iv_mode       = gc_posrel_mode-insert
            is_data       = ls_data
            iv_orgunit    = abap_true
            iv_costcenter = abap_true
          IMPORTING
            ev_is_ok  = DATA(lv_posrel_ok)
        ).

        CLEAR lt_hr_return.
        IF lv_posrel_ok = abap_true.
          APPEND VALUE #( type       = if_abap_behv_message=>severity-success
                          id         = zcl_atg_mdm_constants=>gc_mda_msgid
                          number     = '050'
                          message_v1 = ls_data-employeenumber
                         ) TO lt_hr_return.
        ELSE.
          APPEND VALUE #( type       = if_abap_behv_message=>severity-error
                          id         = zcl_atg_mdm_constants=>gc_mda_msgid
                          number     = '051'
                          message_v1 = ls_data-employeenumber
                         ) TO lt_hr_return.
        ENDIF.

        "write to application log
        write_appl_log(
          iv_subobject      = gc_appl_log_subobj-create_employee
          iv_employeenumber = ls_data-employeenumber
          it_return         = CORRESPONDING #( lt_hr_return )
        ).

      ENDIF.

      CLEAR: lt_prelp, lt_hr_return, lt_bapipakey, lt_modified_keys, ls_hr_return.
      CLEAR: lv_ok, lv_posrel_ok.

    ENDLOOP.

    "collect employees and managers
    DATA(lt_employeenumber) = VALUE gtt_employeenumber( FOR ls_data_l IN it_data
                                     ( ls_data_l-employeenumber ) ).
    lt_employeenumber = VALUE #( BASE lt_employeenumber
                                 FOR GROUPS lv_grp OF ls_data_l IN it_data
                                 GROUP BY ( linemanager = ls_data_l-linemanager )
                                ( lv_grp-linemanager ) ).

    SORT lt_employeenumber.
    DELETE ADJACENT DUPLICATES FROM lt_employeenumber.

    "check if managers and employees created
    get_db_data(
      EXPORTING
        it_employeenumber = lt_employeenumber
        iv_minimaster     = abap_true
      IMPORTING
        et_minimaster     = DATA(lt_minimaster)
    ).

    LOOP AT it_data INTO ls_data WHERE linemanager IS NOT INITIAL.

      "check to avoid ASSERT violation when employee/ line manager does not exist
      CHECK line_exists( lt_minimaster[ employeenumber = ls_data-employeenumber ] ).

      IF line_exists( lt_minimaster[ employeenumber = ls_data-linemanager ] ).

        assign_manager(
          EXPORTING
            iv_employee    = ls_data-employeenumber
            iv_manager     = ls_data-linemanager
            iv_commit      = abap_true
            iv_destination = lv_destination
          IMPORTING
            ev_is_ok    = lv_ok
            es_return   = ls_hr_return
        ).

      ELSE.
        CLEAR ls_hr_return.
        ls_hr_return = VALUE #( type       = if_abap_behv_message=>severity-error
                                id         = zcl_atg_mdm_constants=>gc_mda_msgid
                                number     = '041'
                                message_v1 = ls_data-linemanager
                                ).
      ENDIF.

      "overwrite return message when manager successfully assigned
      IF lv_ok = abap_true.
        CLEAR ls_hr_return.
        ls_hr_return = VALUE #( type       = if_abap_behv_message=>severity-success
                                id         = zcl_atg_mdm_constants=>gc_mda_msgid
                                number     = '031'
                                message_v1 = ls_data-linemanager
                                message_v2 = ls_data-employeenumber
                              ).
      ENDIF.

      "write to application log
      write_appl_log(
        iv_subobject      = gc_appl_log_subobj-create_employee
        iv_employeenumber = ls_data-employeenumber
        it_return         = VALUE #( ( ls_hr_return ) )
      ).

      CLEAR: lv_ok, ls_hr_return.

    ENDLOOP.

  ENDMETHOD.


  METHOD determine_data_operation.
*&---------------------------------------------------------------------*
*& Method DETERMINE_DATA_OPERATION                                     *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  17/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& Distinguish records for create and update
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          *
*&---------------------------------------------------------------------*

    DATA(lt_employeenumber) = VALUE gtt_employeenumber( FOR ls_data_l IN it_data
                                                      ( ls_data_l-employeenumber ) ).

    get_db_data(
      EXPORTING
        it_employeenumber = lt_employeenumber
        iv_minimaster     = abap_true
      IMPORTING
        et_minimaster     = DATA(lt_minimaster)
    ).

    "determine create or update by checking existing records
    LOOP AT it_data INTO DATA(ls_data).
      IF line_exists( lt_minimaster[ employeenumber = ls_data-employeenumber ] ).
        APPEND ls_data TO et_to_update.
      ELSE.
        APPEND ls_data TO et_to_create.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.


  METHOD get_instance.
*&---------------------------------------------------------------------*
*& Method GET_INSTANCE                                                 *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  17/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& Get helper class instance. If no, create new instance for the session.
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          *
*&---------------------------------------------------------------------*

    IF go_instance IS NOT BOUND.
      go_instance = NEW zcl_mda_hrminimaster( ).

      "get mapping table values
      go_instance->gt_mapping = go_instance->get_mapping_data( ).

      "get parameter table maintained data
      go_instance->gs_param = go_instance->get_param_data( ).

    ENDIF.

    ro_instance = go_instance.

  ENDMETHOD.


  METHOD prepare_infotype_create.
*&---------------------------------------------------------------------*
*& Method PREPARE_INFOTYPE_CREATE                                      *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  17/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& Prepare Info Type record values to pass to create method
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          *
*& 25/08/2025   Sharmaan F    DS4K904205  Defect 3-12221 (IST 2)       *
*& 16/01/2026   Madhavi K     DS4K908914  Give a fixed date for DOB    *
*&---------------------------------------------------------------------*

    DATA:ls_prelp TYPE zif_mda_wrap_hire_empl=>zif_mda_hcm_empl_infotyp_util~gty_prelp.

*"--------------------------Common---------------------------------------

    "prepare common key data
    DATA(ls_pskey) = VALUE zif_mda_hcm_empl_infotyp_util=>gty_pskey(
                              pernr = is_data-employeenumber
                              begda = is_data-joiningdate
                              endda = is_data-endingdate
                            ).

    DATA(lt_employeenumber) = VALUE gtt_employeenumber( ( is_data-employeenumber ) ).

    "get country, user ID and email
    get_db_data(
      EXPORTING
        it_employeenumber = lt_employeenumber
        iv_companycode    = abap_true
        iv_communication  = abap_true
      IMPORTING
        et_companycode    = DATA(lt_companycode)
        et_communication  = DATA(lt_communication)
    ).

*"--------------------------P0001-----------------------------------------

    "prepare P0001 organization assignment info type
    zcl_mda_hcm_empl_infotyp_util=>cast_pnnnn_to_prelp(
        EXPORTING
          is_pnnnn = VALUE zif_mda_hcm_empl_infotyp_util=>gty_infty_orgassign(
                        BASE CORRESPONDING #( ls_pskey )
                        infty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-organization_assign
                        bukrs = is_data-companycode
                        werks = CONV werks_d( is_data-companycode )
                        btrtl = CONV btrtl( is_data-companycode )
*                        kostl = is_data-costcenter "-DS4K904205
                        persg = zif_mda_hcm_empl_infotyp_util=>gc_hcm_emplgroup-atgcommon
                        persk = zif_mda_hcm_empl_infotyp_util=>gc_hcm_emplsubgroup-atgcommon
                        abkrs = zif_mda_hcm_empl_infotyp_util=>gc_hcm_payrollarea-monthly
                        )
       IMPORTING
         es_prelp = ls_prelp
         ).
    APPEND ls_prelp TO et_prelp.
    CLEAR ls_prelp.

*----------------------------P0006----------------------------------------

    "get country of company code to pass as employee address country
    DATA(lv_country) = VALUE #( lt_companycode[ companycode = is_data-companycode ]-country OPTIONAL ).

    "prepare P0006 addresses info type
    zcl_mda_hcm_empl_infotyp_util=>cast_pnnnn_to_prelp(
        EXPORTING
          is_pnnnn = VALUE zif_mda_hcm_empl_infotyp_util=>gty_infty_address(
                        BASE CORRESPONDING #( ls_pskey )
                        infty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-address
                        subty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_subtype-permanent_residence
                        anssa = '1'
                        land1 = lv_country
                        )
       IMPORTING
         es_prelp = ls_prelp
         ).
    APPEND ls_prelp TO et_prelp.
    CLEAR ls_prelp.

*"--------------------------P0002-----------------------------------------

    "prepare P0002 personal data info type based on country due to country specific secondary info type
    CASE lv_country.
      WHEN zif_mda_hcm_empl_infotyp_util=>gc_hcm_country-kuwait. "P0002/ P3351
        zcl_mda_hcm_empl_infotyp_util=>cast_pnnnn_to_prelp(
            EXPORTING
              is_pnnnn = VALUE zif_mda_hcm_empl_infotyp_util=>gty_infty_personal_kw(
                            BASE CORRESPONDING #( ls_pskey )
                            infty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-personal
                            vorna = is_data-firstname
                            nachn = is_data-lastname
                            gbdat = gv_dob "ls_pskey-begda
                            sprsl = 'E'

                            "3351 specific fields
                            vorne = is_data-firstname
                            nachm = is_data-lastname
                                    )
           IMPORTING
             es_prelp = ls_prelp
             ).
        APPEND ls_prelp TO et_prelp.
        CLEAR ls_prelp.

      WHEN zif_mda_hcm_empl_infotyp_util=>gc_hcm_country-qatar. "P0002/ P3302
        zcl_mda_hcm_empl_infotyp_util=>cast_pnnnn_to_prelp(
            EXPORTING
              is_pnnnn = VALUE zif_mda_hcm_empl_infotyp_util=>gty_infty_personal_qa(
                            BASE CORRESPONDING #( ls_pskey )
                            infty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-personal
                            vorna = is_data-firstname
                            nachn = is_data-lastname
                            gbdat = gv_dob "ls_pskey-begda
                            sprsl = 'E'

                            "3351 specific fields
                            vorne = is_data-firstname
                            nachm = is_data-lastname
                                    )
           IMPORTING
             es_prelp = ls_prelp
             ).
        APPEND ls_prelp TO et_prelp.
        CLEAR ls_prelp.

      WHEN OTHERS. "P0002
        zcl_mda_hcm_empl_infotyp_util=>cast_pnnnn_to_prelp(
            EXPORTING
              is_pnnnn = VALUE zif_mda_hcm_empl_infotyp_util=>gty_infty_personal(
                            BASE CORRESPONDING #( ls_pskey )
                            infty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-personal
                            vorna = is_data-firstname
                            nachn = is_data-lastname
                            gbdat = gv_dob "ls_pskey-begda
                            sprsl = 'E'
                                    )
           IMPORTING
             es_prelp = ls_prelp
             ).
        APPEND ls_prelp TO et_prelp.
        CLEAR ls_prelp.
    ENDCASE.

*----------------------------P0105----------------------------------------

    "note-> 1. the user ID is created in SAP via active directory first before the HR master record is created
    "       2. user ID is number and employee ID number is identical for an employee

    "get userid
    DATA(ls_communication) = VALUE #( lt_communication[ employeenumber = is_data-employeenumber ] OPTIONAL ).

    "prepare P0105 communication info type for userID subtype
    zcl_mda_hcm_empl_infotyp_util=>cast_pnnnn_to_prelp(
        EXPORTING
          is_pnnnn = VALUE zif_mda_hcm_empl_infotyp_util=>gty_infty_communication(
                        BASE CORRESPONDING #( ls_pskey )
                        infty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-communication
                        subty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_subtype-userid
                        usrid = COND #( WHEN ls_communication-userid IS NOT INITIAL
                                        THEN ls_communication-userid
                                        ELSE |{ is_data-employeenumber ALPHA = OUT }| )
                        )
       IMPORTING
         es_prelp = ls_prelp
         ).
    APPEND ls_prelp TO et_prelp.
    CLEAR ls_prelp.

    IF ls_communication-email IS NOT INITIAL.

      "prepare P0105 communication info type for userID email subtype
      zcl_mda_hcm_empl_infotyp_util=>cast_pnnnn_to_prelp(
          EXPORTING
            is_pnnnn = VALUE zif_mda_hcm_empl_infotyp_util=>gty_infty_communication(
                          BASE CORRESPONDING #( ls_pskey )
                          infty      = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-communication
                          subty      = zif_mda_hcm_empl_infotyp_util=>gc_hcm_subtype-employee_email
                          usrid_long = ls_communication-email
                          )
         IMPORTING
           es_prelp = ls_prelp
           ).
      APPEND ls_prelp TO et_prelp.
      CLEAR ls_prelp.

    ELSE.

      "if user ID available with no email ID write to application log
      IF ls_communication-userid IS NOT INITIAL.

        write_appl_log(
          iv_subobject      = gc_appl_log_subobj-create_employee
          iv_employeenumber = is_data-employeenumber
          it_return         = VALUE zif_mda_hcm_empl_infotyp_util=>gtt_hr_return(
                              ( type       = if_abap_behv_message=>severity-error
                                id         = zcl_atg_mdm_constants=>gc_mda_msgid
                                number     = '038' ) )
          ).
      ENDIF.

    ENDIF.

*----------------------------P0041----------------------------------------

    "preserve original joining date
    zcl_mda_hcm_empl_infotyp_util=>cast_pnnnn_to_prelp(
        EXPORTING
         is_pnnnn = VALUE zif_mda_hcm_empl_infotyp_util=>gty_infty_datespec(
                          BASE CORRESPONDING #( ls_pskey )
                          infty      = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-date_specifications
                          dar01      = zif_mda_hcm_empl_infotyp_util=>gc_hcm_datetype-hire
                          dat01      = gv_orig_joiningdate
                          )
           IMPORTING
             es_prelp = ls_prelp
             ).
    APPEND ls_prelp TO et_prelp.
    CLEAR ls_prelp.

  ENDMETHOD.


  METHOD assign_manager.
*&---------------------------------------------------------------------*
*& Method ASSIGN_MANAGER                                               *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  17/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& Manager Maintain is performed using a wrapper method for SAP class
*& CL_HRBAS_PD_OBJECT.
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          *
*&---------------------------------------------------------------------*

    zcl_mda_wrap_factory_linemgr=>create_instance( )->maintain_linemgr_of_empl(
     EXPORTING
      iv_employee    = iv_employee
      iv_linemanager = iv_manager
      iv_commit      = iv_commit
      iv_destination = iv_destination
     IMPORTING
      ev_is_ok       = ev_is_ok
      es_return      = es_return
    ).
  ENDMETHOD.


  METHOD get_db_data.
*&---------------------------------------------------------------------*
*& Method GET_DB_DATA                                                  *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  17/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          *
*&---------------------------------------------------------------------*

    TYPES: BEGIN OF lty_user,
             userid         TYPE i_user-userid,
             employeenumber TYPE z_r_mda_hrminimaster-employeenumber,
           END OF lty_user.
    TYPES: ltt_user TYPE TABLE OF lty_user WITH KEY userid.

    "HR MiniMaster data
    IF iv_minimaster = abap_true.
      SELECT FROM z_r_mda_hrminimaster AS db
          INNER JOIN @it_employeenumber AS lc ON db~employeenumber = lc~table_line
          FIELDS db~*
          INTO TABLE @et_minimaster.
      IF sy-subrc <> 0.
        CLEAR et_minimaster.
      ENDIF.
    ENDIF.

    "Company Code-country data
    IF iv_companycode = abap_true.
      SELECT FROM i_companycode
        FIELDS companycode, country
        INTO TABLE @et_companycode.
      IF sy-subrc <> 0.
        CLEAR et_companycode.
      ENDIF.
    ENDIF.

    "user ID and email data
    IF iv_communication = abap_true.
      DATA(lt_user) = VALUE ltt_user( FOR lv_employeenumber IN it_employeenumber
                                    ( employeenumber = lv_employeenumber
                                      userid         = CONV #( lv_employeenumber+2(6) ) ) ).

      SELECT FROM i_user WITH PRIVILEGED ACCESS AS usr
      INNER JOIN @lt_user AS pid ON usr~userid = pid~userid
      LEFT OUTER JOIN i_addressemailaddress_2 WITH PRIVILEGED ACCESS AS eml
        ON usr~addressid       = eml~addressid
       AND usr~addresspersonid = eml~addresspersonid
      FIELDS pid~employeenumber, usr~userid, eml~emailaddress
      INTO TABLE @et_communication.
      IF sy-subrc <> 0.
        CLEAR et_communication.
      ENDIF.
    ENDIF.

  ENDMETHOD.


  METHOD write_appl_log.
*&---------------------------------------------------------------------*
*& Method WRITE_APPL_LOG                                               *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  17/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& Write to Application log (SGL1).
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          *
*&---------------------------------------------------------------------*

    "if log exists add items to existing log
    TRY.
        DATA(lo_log) = VALUE #( gt_appl_log[ employeenumber = iv_employeenumber ]-log ).

        LOOP AT it_return INTO DATA(ls_return).
          DATA(lo_bapi) = cl_bali_message_setter=>create_from_bapiret2(
                          CORRESPONDING #( ls_return ) ).
          TRY.
              lo_log->add_item( lo_bapi ).
            CATCH cx_bali_runtime.
          ENDTRY.
        ENDLOOP.

      CATCH cx_sy_itab_line_not_found.

        TRY.
            "create log object
            lo_log = cl_bali_log=>create( ).

            "create and set header
            DATA(lo_header) = cl_bali_header_setter=>create(
                                object      = gc_appl_log_obj
                                subobject   = iv_subobject
                                external_id = CONV #( iv_employeenumber )
                              ).
            lo_log->set_header( header = lo_header ).

            LOOP AT it_return INTO ls_return.
              lo_bapi = cl_bali_message_setter=>create_from_bapiret2(
                                 CORRESPONDING #( ls_return ) ).

              lo_log->add_item( lo_bapi ).
            ENDLOOP.

            "store each employee log in global variable
            INSERT VALUE #( employeenumber = iv_employeenumber
                            log            = lo_log
                          ) INTO TABLE gt_appl_log.
          CATCH cx_bali_runtime.
        ENDTRY.

    ENDTRY.


  ENDMETHOD.


  METHOD update_employee.
*&---------------------------------------------------------------------*
*& Method UPDATE_EMPLOYEE                                              *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  17/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& Wrapper method for classic HR_INFOTYPE_OPERATION function module is
*& used to update the info types when a delta change has been identified.
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          *
*& 25/08/2025   Sharmaan F    DS4K904205  Defect 3-12221 (IST 2)       *
*&---------------------------------------------------------------------*

    DATA(lv_ok) = VALUE abap_bool( ). "+DS4K904205
    DATA(lv_no_rec) = VALUE abap_bool( ). "+DS4K904205

    DATA(lv_destination) = CONV string( 'NONE' ).
***-------------------------------------------------------------------------------------------------***
***                               PREPARE
***-------------------------------------------------------------------------------------------------***

    DATA: lt_p0000 TYPE zif_mda_hcm_empl_infotyp_util=>gtt_infty_action,
          lt_p0001 TYPE zif_mda_hcm_empl_infotyp_util=>gtt_infty_orgassign,
          lt_p0002 TYPE zif_mda_hcm_empl_infotyp_util=>gtt_infty_personal,
          lt_p0105 TYPE zif_mda_hcm_empl_infotyp_util=>gtt_infty_communication.

    "collect employees and managers
    DATA(lt_employeenumber) = VALUE gtt_employeenumber( FOR ls_data_l IN it_data
                                     ( ls_data_l-employeenumber ) ).
    lt_employeenumber = VALUE #( BASE lt_employeenumber
                                 FOR GROUPS lv_grp OF ls_data_l IN it_data
                                 GROUP BY ( linemanager = ls_data_l-linemanager )
                                ( lv_grp-linemanager ) ).

    SORT lt_employeenumber.
    DELETE ADJACENT DUPLICATES FROM lt_employeenumber.

    get_db_data(
      EXPORTING
        it_employeenumber = lt_employeenumber
        iv_minimaster     = abap_true
        iv_companycode    = abap_true
        iv_communication  = abap_true
      IMPORTING
        et_minimaster     = DATA(lt_db_data)
        et_companycode    = DATA(lt_companycode)
        et_communication  = DATA(lt_communication)

    ).

    LOOP AT it_data INTO DATA(ls_data).

      "check mandatory fields
      check_input_entry(
        IMPORTING
          es_return = DATA(ls_hr_return)
        CHANGING
          cs_data  = ls_data
      ).

      "do not proceed if check input failed
      IF ls_hr_return-type = CONV sy-msgty( if_abap_behv_message=>severity-error ).
        write_appl_log(
                    iv_subobject      = gc_appl_log_subobj-update_employee
                    iv_employeenumber = ls_data-employeenumber
                    it_return         = VALUE #( ( ls_hr_return ) )
                  ).
        CLEAR ls_hr_return.
        CONTINUE.
      ENDIF.


      TRY.
          DATA(ls_db_data) = VALUE #( lt_db_data[ employeenumber = ls_data-employeenumber ] OPTIONAL ).
          DATA(lv_subrc) = VALUE sy-subrc( ).

          "assumption -> an active employee's ending date is always 99991231

***--------------------------------Start of delta changes check--------------------------------------***

          "already inactive
          IF ls_db_data-status = zif_mda_hcm_empl_infotyp_util=>gc_hcm_employstatus-withdrawn.
            DATA(lv_empl_withdrawn) = abap_true.

            "employment status has changed to inactive
          ELSEIF ls_data-status <> ls_db_data-status AND
             ls_data-status = zif_mda_hcm_empl_infotyp_util=>gc_hcm_employstatus-withdrawn.

            lv_empl_withdrawn = abap_true.

            zcl_mda_hcm_empl_infotyp_util=>read_infotype(
              EXPORTING
                iv_pernr         = ls_data-employeenumber
                iv_infty         = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-actions
                iv_begda         = ls_data-endingdate
                iv_endda         = ls_db_data-endingdate
              IMPORTING
                ev_subrc         = lv_subrc
                et_infty         = lt_p0000
            ).

            DATA(ls_p0000) = VALUE #( lt_p0000[ 1 ] OPTIONAL ).
            IF ls_p0000 IS NOT INITIAL.
              ls_p0000 = VALUE #( BASE ls_p0000
                                  begda = ls_data-endingdate
                                  endda = ls_db_data-endingdate
                                  stat2 = ls_data-status
                                  massn = zif_mda_hcm_empl_infotyp_util=>gc_hcm_action-leaving
                                  ).
            ENDIF.
            CLEAR: lv_subrc.



***------------------Begin of +DS4K904205----------------------***

            zcl_mda_hcm_empl_infotyp_util=>read_infotype(
                  EXPORTING
                    iv_pernr         = ls_data-employeenumber
                    iv_infty         = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-organization_assign
                    iv_begda         = cl_abap_context_info=>get_system_date( )
                    iv_endda         = ls_db_data-endingdate
                  IMPORTING
                    ev_subrc         = lv_subrc
                    et_infty         = lt_p0001
                ).

                DATA(ls_p0001) = VALUE #( lt_p0001[ 1 ] OPTIONAL ).
                IF ls_p0001 IS NOT INITIAL.
                  ls_p0001 = VALUE #( BASE ls_p0001
                                      begda = cl_abap_context_info=>get_system_date( )
                                      endda = ls_db_data-endingdate

                                      "clear position when leaving
                                      plans = space
                                      ).
                ENDIF.
                CLEAR lv_subrc.
***------------------End of +DS4K904205----------------------***
          ENDIF.

          "if employee is withdrawn, skip other delta change checks
          IF lv_empl_withdrawn = abap_false.

            "when company code changed update both action and company code info types
            IF ls_data-companycode <> ls_db_data-companycode.

***------------------Begin of +DS4K904205----------------------***

              CLEAR lv_ok.

              "set organization unit relationship first before processing PA info type update
              assign_relationship(
                EXPORTING
                  iv_mode       = gc_posrel_mode-update
                  is_data       = ls_data
                  iv_orgunit    = abap_true
               IMPORTING
                  ev_is_ok      = lv_ok
              ).

              CLEAR ls_hr_return.
              IF lv_ok = abap_true.
                ls_hr_return =  VALUE #( type       = if_abap_behv_message=>severity-success
                                         id         = zcl_atg_mdm_constants=>gc_mda_msgid
                                         number     = '053'
                                         message_v1 = 'Company Code'(001)
                                         message_v2 = ls_data-employeenumber
                                       ).
              ELSE.
                ls_hr_return = VALUE #( type       = if_abap_behv_message=>severity-error
                                        id         = zcl_atg_mdm_constants=>gc_mda_msgid
                                        number     = '054'
                                        message_v1 = 'Company Code'(001)
                                        message_v2 = ls_data-employeenumber
                                      ).
              ENDIF.

              "write to application log
              write_appl_log(
                iv_subobject      = gc_appl_log_subobj-update_employee
                iv_employeenumber = ls_data-employeenumber
                it_return         = VALUE #( ( CORRESPONDING #( ls_hr_return ) ) )
              ).

              DATA(lv_costcenter_changed) = abap_true.

***------------------End of +DS4K904205----------------------***

              IF lv_ok = abap_true. "+DS4K904205

                zcl_mda_hcm_empl_infotyp_util=>read_infotype(
                    EXPORTING
                      iv_pernr         = ls_data-employeenumber
                      iv_infty         = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-actions
                      iv_begda         = cl_abap_context_info=>get_system_date( )
                      iv_endda         = ls_db_data-endingdate
                    IMPORTING
                      ev_subrc         = lv_subrc
                      et_infty         = lt_p0000
                  ).

                CLEAR ls_p0000. "+DS4K904205
                ls_p0000 = VALUE #( lt_p0000[ 1 ] OPTIONAL ).
                IF ls_p0000 IS NOT INITIAL.
                  ls_p0000 = VALUE #( BASE ls_p0000
                                      begda = cl_abap_context_info=>get_system_date( )
                                      endda = ls_db_data-endingdate
                                      massn = zif_mda_hcm_empl_infotyp_util=>gc_hcm_action-orgreassign
                                      ).
                ENDIF.
                CLEAR lv_subrc.

                zcl_mda_hcm_empl_infotyp_util=>read_infotype(
                  EXPORTING
                    iv_pernr         = ls_data-employeenumber
                    iv_infty         = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-organization_assign
                    iv_begda         = cl_abap_context_info=>get_system_date( )
                    iv_endda         = ls_db_data-endingdate
                  IMPORTING
                    ev_subrc         = lv_subrc
                    et_infty         = lt_p0001
                ).

                CLEAR ls_p0001. "+DS4K904205
                ls_p0001 = VALUE #( lt_p0001[ 1 ] OPTIONAL ).
                IF ls_p0001 IS NOT INITIAL.
                  ls_p0001 = VALUE #( BASE ls_p0001
                                      begda = cl_abap_context_info=>get_system_date( )
                                      endda = ls_db_data-endingdate
*                                    kostl = ls_data-costcenter "-DS4K904205
                                      bukrs = ls_data-companycode
                                      werks = CONV werks_d( ls_data-companycode )
                                      btrtl = CONV btrtl( ls_data-companycode )

                                      "Begin of +DS4K904205
                                      "clear position and org unit
                                      plans = space
                                      orgeh = space
                                      vdsk1 = CONV vdsk1( ls_data-companycode )
                                      "End of +DS4K904205
                                      ).
                ENDIF.
                CLEAR lv_subrc.

              ENDIF. "+DS4K904205
            ENDIF.


            "only cost center changed
            IF ls_data-costcenter  <> ls_db_data-costcenter AND
               ls_data-companycode = ls_db_data-companycode.

****------------------Begin of -DS4K904205----------------------***
*              zcl_mda_hcm_empl_infotyp_util=>read_infotype(
*                EXPORTING
*                  iv_pernr         = ls_data-employeenumber
*                  iv_infty         = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-organization_assign
*                  iv_begda         = cl_abap_context_info=>get_system_date( )
*                  iv_endda         = ls_db_data-endingdate
*                IMPORTING
*                  ev_subrc         = lv_subrc
*                  et_infty         = lt_p0001
*              ).
*
*              ls_p0001 = VALUE #( lt_p0001[ 1 ] OPTIONAL ).
*              IF ls_p0001 IS NOT INITIAL.
*                ls_p0001 = VALUE #( BASE ls_p0001
*                                    begda = cl_abap_context_info=>get_system_date( )
*                                    endda = ls_db_data-endingdate
*                                    kostl = ls_data-costcenter
*                                  ).
*
*              ENDIF.
*              CLEAR lv_subrc.
***------------------End of -DS4K904205----------------------***

              "cost center updated via position relationship
              lv_costcenter_changed = abap_true. "+DS4K904205

            ENDIF.


            "name has changed
            IF ls_data-firstname <> ls_db_data-firstname OR
               ls_data-lastname  <> ls_db_data-lastname.

              zcl_mda_hcm_empl_infotyp_util=>read_infotype(
                EXPORTING
                  iv_pernr         = ls_data-employeenumber
                  iv_infty         = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-personal
                  iv_begda         = ls_db_data-joiningdate
                  iv_endda         = ls_db_data-endingdate
                IMPORTING
                  ev_subrc         = lv_subrc
                  et_infty         = lt_p0002
              ).

              DATA(ls_p0002) = VALUE #( lt_p0002[ 1 ] OPTIONAL ).
              IF ls_p0002 IS NOT INITIAL.
                ls_p0002-vorna = ls_data-firstname.
                ls_p0002-nachn = ls_data-lastname.
                ls_p0002-sprsl = COND #( WHEN ls_p0002-sprsl IS NOT INITIAL
                                         THEN ls_p0002-sprsl ELSE 'E' ).
              ENDIF.
            ENDIF.

            "user ID and email is not available in payload hence delta change check will happen against
            "HR table P0105 and SAP user ID tables(source for employee user ID and email)
*            TRY.
            DATA(ls_communication) = VALUE #( lt_communication[ employeenumber = ls_data-employeenumber ] OPTIONAL ).

            zcl_mda_hcm_empl_infotyp_util=>read_infotype(
                EXPORTING
                  iv_pernr         = ls_data-employeenumber
                  iv_infty         = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-communication
                  iv_begda         = ls_db_data-joiningdate
                  iv_endda         = ls_db_data-endingdate
                IMPORTING
                  ev_subrc         = lv_subrc
                  et_infty         = lt_p0105
              ).

            "delta check for User ID
            TRY.
                DATA(ls_p0105_usr) = VALUE #( lt_p0105[ subty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_subtype-userid ] ).
                CLEAR ls_p0105_usr.

                "delta check User email
                IF ls_communication-email IS NOT INITIAL.
                  ls_communication-email = to_upper( ls_communication-email ).
                  TRY.
                      DATA(lv_email_mod) = VALUE zif_mda_hcm_empl_infotyp_util=>gty_var-operation( ).
                      DATA(ls_p0105_eml) = VALUE #( lt_p0105[ subty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_subtype-employee_email ] ).
                      "modify PA0105 record for user email

                      IF ls_communication-email <> ls_p0105_eml-usrid_long.
                        lv_email_mod = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infoty_operation-modify.

                        "modify PA0105 record for user email
                        ls_p0105_eml = VALUE #( pernr = ls_db_data-employeenumber
                                                infty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-communication
                                                subty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_subtype-employee_email
                                                begda = ls_db_data-joiningdate
                                                endda = ls_db_data-endingdate
                                                usrid_long = ls_communication-email ).
                      ELSE.
                        CLEAR ls_p0105_eml.
                      ENDIF.
                    CATCH cx_sy_itab_line_not_found.

                      lv_email_mod = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infoty_operation-insert.

                      "create new PA0105 record for user email
                      ls_p0105_eml = VALUE #( pernr = ls_db_data-employeenumber
                                              infty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-communication
                                              subty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_subtype-employee_email
                                              begda = ls_db_data-joiningdate
                                              endda = ls_db_data-endingdate
                                              usrid_long = ls_communication-email ).

                  ENDTRY.

                ELSE.

                  CLEAR ls_p0105_eml.

                  "if user ID available but no email ID write to application log
                  IF ls_communication-userid IS NOT INITIAL.
                    write_appl_log(
                      iv_subobject      = gc_appl_log_subobj-update_employee
                      iv_employeenumber = ls_data-employeenumber
                      it_return         = VALUE zif_mda_hcm_empl_infotyp_util=>gtt_hr_return(
                                          ( type       = if_abap_behv_message=>severity-error
                                            id         = zcl_atg_mdm_constants=>gc_mda_msgid
                                            number     = '038' ) )
                      ).
                  ENDIF.
                ENDIF.
              CATCH cx_sy_itab_line_not_found.
                "create new PA0105 record for user ID
                ls_p0105_usr = VALUE #( pernr = ls_db_data-employeenumber
                                        infty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-communication
                                        subty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_subtype-userid
                                        begda = ls_db_data-joiningdate
                                        endda = ls_db_data-endingdate
                                        usrid = COND #( WHEN ls_communication-userid IS NOT INITIAL
                                                        THEN ls_communication-userid
                                                        ELSE |{ ls_data-employeenumber ALPHA = OUT }| )
                                       ).
            ENDTRY.

            "line manager has changed
            IF ls_data-linemanager <> ls_db_data-linemanager.
              IF ls_data-linemanager IS INITIAL.

                CLEAR: lv_ok, lv_no_rec.

                "when line manager is removed and no new manager assigned delimit existing record
                delimit_relationship(
                  EXPORTING
                    iv_mode         = gc_posrel_mode-update
                    iv_delimit_date = CONV #( cl_abap_context_info=>get_system_date( ) )
                    iv_hcm_obid     = ls_data-employeenumber
                    iv_manager      = abap_true
                  IMPORTING
                    ev_is_ok        = lv_ok
                    ev_no_rec       = lv_no_rec
                ).

                CLEAR ls_hr_return.
                IF lv_no_rec = abap_false.
                  IF lv_ok = abap_true.
                    "existing line manager delimit successful
                    ls_hr_return = VALUE #( type       = if_abap_behv_message=>severity-success
                                            id         = zcl_atg_mdm_constants=>gc_mda_msgid
                                            number     = '055'
                                            message_v1 = ls_data-linemanager
                                            message_v2 = 'Successful'(004)
                                    ).

                  ELSE.
                    "existing line manager delimit failed
                    ls_hr_return = VALUE #( type       = if_abap_behv_message=>severity-error
                                            id         = zcl_atg_mdm_constants=>gc_mda_msgid
                                            number     = '055'
                                            message_v1 = ls_data-linemanager
                                            message_v2 = 'Failed'(004)
                                    ).
                  ENDIF.
                ENDIF.

              ELSE.
                IF line_exists( lt_db_data[ employeenumber = ls_data-linemanager ] ).
                  DATA(lv_linemanager_upd) = abap_true.
                ELSE.

                  "line manager does not exist log message
                  CLEAR ls_hr_return.
                  ls_hr_return = VALUE #( type       = if_abap_behv_message=>severity-error
                                          id         = zcl_atg_mdm_constants=>gc_mda_msgid
                                          number     = '041'
                                          message_v1 = ls_data-linemanager
                                  ).
                ENDIF.
              ENDIF.

              "write to application log
              write_appl_log(
                iv_subobject      = gc_appl_log_subobj-update_employee
                iv_employeenumber = ls_data-employeenumber
                it_return         = VALUE #( ( ls_hr_return ) )
              ).

            ENDIF.
          ENDIF.
***--------------------------------End of delta changes check----------------------------------------***

***-------------------------------------------------------------------------------------------------***
***                               EXECUTE
***-------------------------------------------------------------------------------------------------***
          FIELD-SYMBOLS: <lf_pnnnn> TYPE any.

          IF ls_p0000           IS NOT INITIAL OR
             ls_p0001           IS NOT INITIAL OR
             ls_p0002           IS NOT INITIAL OR
             ls_p0105_usr       IS NOT INITIAL OR
             ls_p0105_eml       IS NOT INITIAL OR
             lv_linemanager_upd IS NOT INITIAL.

            "enqueue employee
            zcl_mda_hcm_empl_infotyp_util=>lock_employee(
              EXPORTING
                iv_employeenumber = ls_data-employeenumber
              IMPORTING
                es_return         = DATA(ls_return)
            ).

            IF ls_return-type = CONV symsgty( if_abap_behv_message=>severity-error ).

              write_appl_log(
                iv_subobject      = gc_appl_log_subobj-update_employee
                iv_employeenumber = ls_data-employeenumber
                it_return         = VALUE #( ( CORRESPONDING #( ls_return ) ) )
              ).

            ELSE.

***----------------------------------Start HR info types update--------------------------------------***
              DATA(lv_mod) = VALUE zif_mda_hcm_empl_infotyp_util=>gty_var-operation( ).

              DO 5 TIMES.

                CASE sy-index.
                  WHEN 1. "action
                    ASSIGN ls_p0000 TO <lf_pnnnn>.
                    lv_mod = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infoty_operation-insert.

                  WHEN 2. "organizational assignment
                    ASSIGN ls_p0001 TO <lf_pnnnn>.
                    lv_mod = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infoty_operation-insert.

                  WHEN 3. "personal data
                    ASSIGN ls_p0002 TO <lf_pnnnn>.
                    lv_mod = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infoty_operation-modify.

                  WHEN 4. "communication-userid
                    ASSIGN ls_p0105_usr TO <lf_pnnnn>.
                    lv_mod = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infoty_operation-insert.

                  WHEN 5. "communication-email
                    ASSIGN ls_p0105_eml TO <lf_pnnnn>.
                    lv_mod = lv_email_mod.
                ENDCASE.

                CHECK <lf_pnnnn> IS ASSIGNED.
                IF <lf_pnnnn> IS NOT INITIAL.

                  DATA(ls_pskey) = CORRESPONDING zif_mda_hcm_empl_infotyp_util=>gty_pskey( <lf_pnnnn> ).

                  zcl_mda_wrapfact_hr_infotyp_op=>create_instance( )->operation(
                    EXPORTING
                       iv_infty            = ls_pskey-infty
                       iv_number           = ls_pskey-pernr
                       iv_subtype          = ls_pskey-subty
                       iv_validityend      = ls_pskey-endda
                       iv_validitybegin    = ls_pskey-begda
                       is_record           = <lf_pnnnn>
                       iv_operation        = lv_mod
                       iv_nocommit         = abap_false
                       iv_destination      = lv_destination
                    IMPORTING
                       es_return           = ls_return
                       es_key              = DATA(ls_key)
                     ).

                  "overwrite return message when info type successfully updated
                  IF ls_key IS NOT INITIAL.
                    CLEAR ls_return.
                    ls_return = VALUE #( type       = if_abap_behv_message=>severity-success
                                         id         = zcl_atg_mdm_constants=>gc_mda_msgid
                                         number     = '030'
                                         message_v1 = ls_pskey-infty
                                         message_v2 = ls_pskey-pernr ).
                  ENDIF.

                  "write to application log
                  write_appl_log(
                    iv_subobject      = gc_appl_log_subobj-update_employee
                    iv_employeenumber = ls_pskey-pernr
                    it_return         = VALUE #( ( CORRESPONDING #( ls_return ) ) )
                   ).

                  UNASSIGN <lf_pnnnn>.

                ENDIF.

                CLEAR lv_mod.
              ENDDO.
***----------------------------------End HR info types update--------------------------------------***

***----------------------------------Start Line Manager Update----------------------------------------***
              IF lv_linemanager_upd = abap_true.

                CLEAR lv_ok.

                assign_manager(
                  EXPORTING
                   iv_employee    = ls_data-employeenumber
                   iv_manager     = ls_data-linemanager
                   iv_commit      = abap_true
                   iv_destination = lv_destination
                 IMPORTING
                   ev_is_ok    = lv_ok
                   es_return   = ls_hr_return
                   ).


                "overwrite return message when manager successfully assigned
                IF lv_ok = abap_true.
                  CLEAR ls_hr_return.
                  ls_hr_return = VALUE #( type       = if_abap_behv_message=>severity-success
                                          id         = zcl_atg_mdm_constants=>gc_mda_msgid
                                          number     = '031'
                                          message_v1 = ls_data-linemanager
                                          message_v2 = ls_data-employeenumber ).
                ENDIF.

                "write to application log
                write_appl_log(
                  iv_subobject      = gc_appl_log_subobj-update_employee
                  iv_employeenumber = ls_data-employeenumber
                  it_return         = VALUE #( ( CORRESPONDING #( ls_hr_return ) ) )
                ).

              ENDIF.
***----------------------------------End Line Manager Update----------------------------------------***

              "dequeue employee
              zcl_mda_hcm_empl_infotyp_util=>unlock_employee(
               EXPORTING
                iv_employeenumber = ls_data-employeenumber
               IMPORTING
                es_return         = DATA(ls_d_return)
               ).

            ENDIF.
          ENDIF.

****------------------Begin of +DS4K904205----------------------***
          "cost center change happens via relationship assignment (auto synced with PA 0001 infotype)
          IF lv_costcenter_changed = abap_true.

            CLEAR lv_ok.

            "cost center relation change
            assign_relationship(
              EXPORTING
                iv_mode       = gc_posrel_mode-update
                is_data       = ls_data
                iv_costcenter = abap_true
              IMPORTING
                ev_is_ok      = lv_ok
            ).

            CLEAR ls_hr_return.
            IF lv_ok = abap_true.
              ls_hr_return =  VALUE #( type       = if_abap_behv_message=>severity-success
                                       id         = zcl_atg_mdm_constants=>gc_mda_msgid
                                       number     = '053'
                                       message_v1 = 'Cost Center'(002)
                                       message_v2 = ls_data-employeenumber
                                     ).
            ELSE.
              ls_hr_return = VALUE #( type       = if_abap_behv_message=>severity-error
                                      id         = zcl_atg_mdm_constants=>gc_mda_msgid
                                      number     = '054'
                                      message_v1 = 'Cost Center'(002)
                                      message_v2 = ls_data-employeenumber
                                    ).
            ENDIF.

            "write to application log
            write_appl_log(
              iv_subobject      = gc_appl_log_subobj-update_employee
              iv_employeenumber = ls_data-employeenumber
              it_return         = VALUE #( ( CORRESPONDING #( ls_hr_return ) ) )
            ).
          ENDIF.
****------------------End of +DS4K904205----------------------***

        CATCH cx_sy_itab_line_not_found.
          CLEAR ls_db_data.
      ENDTRY.

      CLEAR: lt_p0000, lt_p0001, lt_p0002, lt_p0105.
      CLEAR: ls_p0000, ls_p0001, ls_p0002, ls_p0105_usr, ls_p0105_eml.
      CLEAR: lv_linemanager_upd, lv_ok, ls_return, ls_db_data, ls_hr_return, lv_empl_withdrawn, lv_mod, lv_email_mod.
      CLEAR: lv_costcenter_changed. "+DS4K904205
    ENDLOOP.

  ENDMETHOD.


  METHOD save_appl_log.
*&---------------------------------------------------------------------*
*& Method SAVE_APPL_LOG                                                *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  17/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& Save application log inserts the application log entries collected
*& in create and update employee methods. This method is called in the
*& SAVE sequence of the RAP application.
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          *
*&---------------------------------------------------------------------*

    LOOP AT gt_appl_log INTO DATA(ls_appl_log).
      TRY.
          cl_bali_log_db=>get_instance( )->save_log( ls_appl_log-log ).
        CATCH cx_bali_runtime.
      ENDTRY.
    ENDLOOP.

    IF iv_commit = abap_true.
      COMMIT WORK.
    ENDIF.

  ENDMETHOD.


  METHOD check_input_entry.
*&---------------------------------------------------------------------*
*& Method CHECK_INPUT_ENTRY                                            *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  17/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& Validate input fields have values.
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          *
*&---------------------------------------------------------------------*

    CLEAR: es_return.

    "step 1 assigned mapping value of applicable fields
    assign_mapping(
      IMPORTING
        es_return = DATA(ls_hr_return)
      CHANGING
        cs_data   = cs_data
    ).
    IF ls_hr_return-type = CONV symsgty( if_abap_behv_message=>severity-error ).
      es_return = ls_hr_return.
      RETURN.
    ENDIF.

    "step 2 check mandatory fields
    DATA lr_structdescr TYPE REF TO cl_abap_structdescr.

    "get field names of HRMiniMaster
    lr_structdescr ?= cl_abap_typedescr=>describe_by_data( cs_data ) .
    DATA(lt_components) = lr_structdescr->get_components( ).

    LOOP AT lt_components INTO DATA(ls_components).

      "if optional field skip value check
      IF line_exists( gs_param-optional_fields[ table_line = ls_components-name ] ).
        CONTINUE.
      ENDIF.

      ASSIGN COMPONENT ls_components-name OF STRUCTURE cs_data TO FIELD-SYMBOL(<lf_val>).
      IF <lf_val> IS ASSIGNED AND <lf_val> IS INITIAL.

        "value must exist in mandatory fields, if not collect fields to return message
        IF es_return-message_v1 IS INITIAL.
          es_return-message_v1 = ls_components-name.

        ELSEIF es_return-message_v2 IS INITIAL.
          es_return-message_v2 = ls_components-name.

        ELSEIF es_return-message_v3 IS INITIAL.
          es_return-message_v3 = ls_components-name.

        ELSEIF es_return-message_v4 IS INITIAL.
          es_return-message_v4 = ls_components-name.

        ELSE.
          EXIT.
        ENDIF.
      ENDIF.
    ENDLOOP.

    IF es_return-message_v1 IS NOT INITIAL.
      es_return = VALUE #( BASE es_return
                           type   = if_abap_behv_message=>severity-error
                           id     = zcl_atg_mdm_constants=>gc_mda_msgid
                           number = '032' ).
    ENDIF.

  ENDMETHOD.


  METHOD send_email.

*&---------------------------------------------------------------------*
*& Method SEND_EMAIL                                                   *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  25/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :  Send Error email.
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 25/06/2025   Sharmaan F    DS4K902100  Initial Development          *
*&---------------------------------------------------------------------*

    TYPES: lty_email_address TYPE cl_bcs_mail_message=>ty_address,
           ltt_email_address TYPE TABLE OF lty_email_address WITH DEFAULT KEY.

    DATA: lv_total_records   TYPE i,
          lv_success_records TYPE i,
          lv_failed_records  TYPE i,
          lv_body            TYPE string.


    GET TIME STAMP FIELD DATA(lv_timestamp).

    DATA(lt_error_data) = VALUE gtt_error_data( ).

    LOOP AT gt_appl_log INTO DATA(ls_appl_log).
      TRY.
          DATA(lt_items) = ls_appl_log-log->get_all_items( ).

          DATA(lv_failed) = VALUE abap_boolean( ).

          "read application log messages
          LOOP AT lt_items INTO DATA(ls_item).
            DATA(lo_message) = CAST if_bali_message_getter( ls_item-item ).
            IF lo_message->severity = CONV symsgty( if_abap_behv_message=>severity-error ).
              APPEND VALUE #( employee = ls_appl_log-employeenumber
                              msgid    = lo_message->id
                              msgno    = lo_message->number
                              msgty    = lo_message->severity
                              message  = lo_message->get_message_text( )
                             ) TO lt_error_data.
              lv_failed = abap_true.
            ENDIF.
          ENDLOOP.
        CATCH cx_bali_runtime.
          "handle exception
      ENDTRY.

      "record counts
      IF lv_failed = abap_true.
        lv_failed_records += 1.
      ELSE.
        lv_success_records += 1.
      ENDIF.

    ENDLOOP.

    "no of records not processed as no update was neccessary (same with DB values)
    DATA(lv_nochange_records) = gv_record_lines - ( lv_failed_records + lv_success_records ).

    "don't send if no errors found
    IF lv_failed_records IS INITIAL.
      RETURN.
    ENDIF.

    "Render HTML rows for error table from internal table
    DATA(lv_error_rows) = REDUCE string(
      INIT lv_s = ||
       FOR ls_e IN lt_error_data
      NEXT lv_s = |{ lv_s }<tr><td>{ ls_e-employee }</td><td>{ ls_e-msgty }</td><td>{ ls_e-msgid }</td><td>{ ls_e-msgno }</td><td>{ ls_e-message }</td></tr>| ).

    " Step 2: Compose full HTML email body using string template
    DATA(lv_html) =
      |<html><body>| &
      |<p>This is to inform you that the employee replication job has been completed.| &
      | Errors were however encountered while processing some of the records.</p>| &
      |<p>Please find the summary below:</p>| &
      |<ul>| &
      |<li><b>Total Records Processed:</b> { gv_record_lines }</li>| &
      |<li><b>Records successfully processed:</b> { lv_success_records }</li>| &
      |<li><b>Records failed:</b> { lv_failed_records }</li>| &
      |<li><b>Records no changes detected:</b> { lv_nochange_records }</li>| &
      |<li><b>Job Run Timestamp:</b> { lv_timestamp TIMESTAMP = ISO }</li>| &
      |<li><b>System:</b> SAP S/4HANA - { sy-sysid } { sy-mandt }</li>| &
      |</ul>| &
      |<p><b>Error Details:</b></p>| &
      |<table border="1" cellpadding="5" cellspacing="0">| &
      |<tr><th>Employee&nbsp;ID</th><th>Message&nbsp;Type</th><th>Message&nbsp;ID</th><th>Message&nbsp;Code</th><th>Error&nbsp;Message</th></tr>| &
      |{ lv_error_rows }| &
      |</table>| &
      |<p><b>Action Required:</b><br>Kindly review the failed records and take the necessary corrective actions.</p>| &
      |<p><i>Note: Do not reply to this email, this is a system-generated email message.</i></p>| &
      |<p>Best regards,<br>ATG Team</p>| &
      |</body></html>|.

    "Create and send email using CL_BCS_MAIL_MESSAGE
    TRY.
        "create instance
        DATA(lo_mail) = cl_bcs_mail_message=>create_instance( ).

        "set subject
        lo_mail->set_subject( |SAP HR Mini-Master - employee replication failed| ).

        "set body
        lo_mail->set_main( cl_bcs_mail_textpart=>create_instance( iv_content      = lv_html
                                                                  iv_content_type = 'text/html' ) ).


        DATA(lv_sender_email) = CONV lty_email_address( gs_param-sender_email ).

        DATA(lv_distrlist) = CONV zif_ca_wrap_so_dli_read=>gty_dli_name( gs_param-distribution_list ).
        DATA(lt_receiver_email) = VALUE ltt_email_address( ).

        "get_recipients
        IF lv_distrlist IS NOT INITIAL.
          zcl_ca_wrapfact_so_dli_read=>create_instance( )->read_so_distr_list(
            EXPORTING
              iv_dli_name    = lv_distrlist
              iv_shared_dli  = abap_true
            IMPORTING
              et_dli_entries = DATA(lt_distrlist)
          ).

          lt_receiver_email = VALUE #( FOR ls_distrlist IN lt_distrlist
                                     ( CONV lty_email_address( ls_distrlist-member_adr ) )
                                     ).
        ENDIF.

        IF lv_sender_email IS NOT INITIAL AND
           lt_receiver_email IS NOT INITIAL.

          "add sender email
          lo_mail->set_sender( iv_address = lv_sender_email ).

          "add receiver emails
          LOOP AT lt_receiver_email INTO DATA(lv_receiver_email).
            lo_mail->add_recipient( iv_address = lv_receiver_email ).
          ENDLOOP.

          "send email
          lo_mail->send_async( ).

          IF iv_commit = abap_true.
            COMMIT WORK.
          ENDIF.

        ENDIF.

      CATCH cx_bcs_mail INTO DATA(lx_bcs_mail).
        DATA(lv_error) = lx_bcs_mail->get_text( ).
    ENDTRY.

  ENDMETHOD.


  METHOD get_mapping_data.
*&---------------------------------------------------------------------*
*& Method GET_MAPPING_DATA                                             *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  17/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& Oracle HCM to SAP field value mapping is fetched here. Currently it
*& is for Company Code, Cost Center and Status.
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          *
*&---------------------------------------------------------------------*

    SELECT FROM z_i_mda_hrminimastermap
    FIELDS *
    INTO TABLE @rt_data.
    IF sy-subrc <> 0.
      CLEAR rt_data.
    ENDIF.

  ENDMETHOD.


  METHOD assign_mapping.
*&---------------------------------------------------------------------*
*& Method ASSIGN_MAPPING                                               *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  17/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& Assign corresponding SAP field values using Oracle HCM fields for
*& selected fields.
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          *
*&---------------------------------------------------------------------*

    DATA(lv_businessobject) = VALUE z_i_mda_hrminimastermap-businessobject( ).

    TRY.
        "map Oracle HCM to SAP company code
        CLEAR lv_businessobject.
        lv_businessobject = gc_business_object-companycode.
        cs_data-companycode = VALUE #( gt_mapping[ businessobject = gc_business_object-companycode
                                                   oraclevalue    = cs_data-oraclecompanycode ]-sapvalue ).

        "map Oracle HCM to SAP cost center
        cs_data-oraclecostcenter = to_upper( cs_data-oraclecostcenter ).
        CLEAR lv_businessobject.
        lv_businessobject = gc_business_object-costcenter.
        cs_data-costcenter = VALUE #( gt_mapping[ businessobject = gc_business_object-costcenter
                                                  oraclevalue    = cs_data-oraclecostcenter ]-sapvalue ).
        cs_data-costcenter = |{ cs_data-costcenter ALPHA = IN }|.

        "map Oracle HCM to SAP status
        CLEAR lv_businessobject.
        cs_data-oraclestatus = to_upper( cs_data-oraclestatus ).
        lv_businessobject = gc_business_object-status.
        cs_data-status = VALUE #( gt_mapping[ businessobject = gc_business_object-status
                                              oraclevalue    = cs_data-oraclestatus ]-sapvalue ).
      CATCH cx_sy_itab_line_not_found.

        es_return = VALUE #( type       = if_abap_behv_message=>severity-error
                             id         = zcl_atg_mdm_constants=>gc_mda_msgid
                             number     = '036'
                             message_v1 = SWITCH #( lv_businessobject
                                                    WHEN gc_business_object-companycode THEN 'Company Code'(001)
                                                    WHEN gc_business_object-costcenter  THEN 'Cost Center'(002)
                                                    WHEN gc_business_object-status      THEN 'Status'(003)
                                                   )

                             message_v2 = SWITCH #( lv_businessobject
                                                    WHEN gc_business_object-companycode THEN cs_data-oraclecompanycode
                                                    WHEN gc_business_object-costcenter  THEN cs_data-oraclecostcenter
                                                    WHEN gc_business_object-status      THEN cs_data-oraclestatus
                                                  )

                             message_v3 = SWITCH #( lv_businessobject
                                                    WHEN gc_business_object-companycode THEN 'Company Code'(001)
                                                    WHEN gc_business_object-costcenter  THEN 'Cost Center'(002)
                                                    WHEN gc_business_object-status      THEN 'Status'(003)
                                                  )
                             ).

    ENDTRY.

    "when active, overwrite ending date till end of time '99991231'
    "when inactive and end date is '99991231' initialize it (this is because CPI is passing blank = '99991231' due to date format issue)

    cs_data-endingdate = COND #( WHEN cs_data-status = zif_mda_hcm_empl_infotyp_util=>gc_hcm_employstatus-active
                                 THEN zif_mda_hcm_empl_infotyp_util=>gc_hcm_date-enddate
                                 WHEN cs_data-status     = zif_mda_hcm_empl_infotyp_util=>gc_hcm_employstatus-withdrawn
                                  AND cs_data-endingdate = zif_mda_hcm_empl_infotyp_util=>gc_hcm_date-enddate
                                 THEN zif_mda_hcm_empl_infotyp_util=>gc_hcm_date-initial
                                 ELSE cs_data-endingdate
                                  ).

    "to avoid control indicator error when employees have hiring dates that fall in a fiscal year not configured in the controlling area.
    "this scenario is for handling existing employees hired before the system go-live
    gv_orig_joiningdate = cs_data-joiningdate.
    cs_data-joiningdate = COND #( WHEN gs_param-cutoff_date IS NOT INITIAL AND cs_data-joiningdate < gs_param-cutoff_date
                                  THEN gs_param-cutoff_date
                                  ELSE cs_data-joiningdate ).

  ENDMETHOD.


  METHOD assign_relationship.
*&---------------------------------------------------------------------*
*& Method ASSIGN_RELATIONSHIP                                          *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  25/08/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& create position for employee and assign position relationship for
*& organizational unit, personnel number and cost center
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 25/08/2025   Sharmaan F    DS4K904205  Defect 3-12221 IST 2         *
*&---------------------------------------------------------------------*

    DATA(lv_destination) = CONV string( 'NONE' ).
    DATA(lv_no_rec) = VALUE abap_bool( ).
    DATA(lv_current_date) = cl_abap_context_info=>get_system_date( ).

    IF iv_mode = gc_posrel_mode-update.

      "if current date, delete existing record first before new records inserted
*      IF is_data-joiningdate = lv_current_date.

      delete_relationship(
        EXPORTING
          iv_hcm_obid   = is_data-employeenumber
          iv_orgunit    = iv_orgunit
          iv_costcenter = iv_costcenter
        IMPORTING
          ev_is_ok      = ev_is_ok
          ev_no_rec     = lv_no_rec
          es_return     = es_return
      ).

      IF lv_no_rec = abap_false AND ev_is_ok = abap_false.
        RETURN.
      ENDIF.

*      ELSE.

      "delimit previous record first before new records inserted
      delimit_relationship(
        EXPORTING
          iv_mode         = gc_posrel_mode-insert
          iv_delimit_date = CONV #( cl_abap_context_info=>get_system_date( ) - 1 )
          iv_hcm_obid     = is_data-employeenumber
          iv_orgunit      = iv_orgunit
          iv_costcenter   = iv_costcenter
        IMPORTING
          ev_is_ok        = ev_is_ok
          ev_no_rec       = lv_no_rec
          es_return       = es_return
      ).

*      ENDIF.

      "error occurred. don't proceed to assign relationship
      IF lv_no_rec = abap_false AND ev_is_ok = abap_false.
        RETURN.
      ENDIF.

    ENDIF.



    "prepare records
    prepare_relationship(
      EXPORTING
        iv_mode       = iv_mode
        is_data       = is_data
        iv_orgunit    = iv_orgunit
        iv_costcenter = iv_costcenter
      IMPORTING
        et_iplog = DATA(lt_iplog)
    ).

    "create position and assign relationships
    zcl_mda_wrapf_ins_infotyp_dir=>create_instance( )->insert_infotype_direct(
      EXPORTING
        iv_vtask       = 'D'
        it_wplog       = lt_iplog
        iv_destination = lv_destination
      IMPORTING
        ev_is_ok       = ev_is_ok
        es_return      = es_return
    ).

  ENDMETHOD.


  METHOD prepare_relationship.
*&---------------------------------------------------------------------*
*& Method PREPARE_RELATIONSHIP                                         *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  25/08/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& prepare position for employee and assign position relationship for
*& organizational unit, personnel number and cost center
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 25/08/2025   Sharmaan F    DS4K904205  Defect 3-12221 IST 2         *
*&---------------------------------------------------------------------*

    DATA(ls_object) = VALUE zif_mda_hcm_empl_infotyp_util=>gty_infty_object( ).
    DATA(ls_hri1000) = VALUE zif_mda_wrap_ins_infotype_dir=>gty_hri1000( ).
    DATA(ls_relation) = VALUE zif_mda_hcm_empl_infotyp_util=>gty_infty_relationship( ).
    DATA(ls_hri1001) = VALUE zif_mda_wrap_ins_infotype_dir=>gty_hrip1001( ).

    FIELD-SYMBOLS: <lf_vdata> TYPE any.

    DATA(lv_current_date) = cl_abap_context_info=>get_system_date( ).

    IF iv_mode = gc_posrel_mode-insert.

***----------------------------------Prepare Position--------------------------------------***

      ls_object = VALUE #( plvar = '01'
                           otype = zif_mda_wrap_ins_infotype_dir=>gc_obj_type-position
                           objid = is_data-employeenumber
                           infty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-object
                           istat = '1'
                           langu = sy-langu
                           begda = is_data-joiningdate
                           endda = is_data-endingdate
                          ).

      ls_hri1000 = VALUE #( short = |POS_{ is_data-employeenumber }|
                            stext = |{ is_data-firstname } { is_data-lastname }| ).

      et_iplog = VALUE #( ( VALUE #( BASE CORRESPONDING #( ls_object )
                            vdata = ls_hri1000 ) ) ).

      CLEAR: ls_object, ls_hri1000.

    ENDIF.

***----------------------------------Prepare relationship Org Unit--------------------------------------***

    IF iv_orgunit = abap_true.
      DATA(lv_orgunit) = CONV zif_mda_wrap_ins_infotype_dir=>gty_wplog-objid( is_data-companycode ).

      ls_relation = VALUE #( plvar = '01'
                             otype = zif_mda_wrap_ins_infotype_dir=>gc_obj_type-position
                             objid = is_data-employeenumber
                             infty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-relationship
                             istat = '1'
                             rsign = zif_mda_wrap_ins_infotype_dir=>gc_obj_relationtype-bottom_up
                             relat = zif_mda_wrap_ins_infotype_dir=>gc_obj_relation-organization_unit
                             begda = COND #( WHEN iv_mode = gc_posrel_mode-insert THEN is_data-joiningdate ELSE lv_current_date )
                             endda = is_data-endingdate
                            ).

      ls_hri1001 = VALUE #( sclas = zif_mda_wrap_ins_infotype_dir=>gc_obj_type-orgunit
                            sobid = lv_orgunit ).

      ASSIGN ls_hri1001 TO <lf_vdata> CASTING TYPE c.

      et_iplog = VALUE #( BASE et_iplog
                      ( VALUE #( BASE CORRESPONDING #( ls_relation )
                        subty = zif_mda_wrap_ins_infotype_dir=>gc_bottom_up_subtype-organization_unit
                        vdata = <lf_vdata>
                        varyf = |{ zif_mda_wrap_ins_infotype_dir=>gc_obj_type-orgunit } { lv_orgunit }| ) )
                       ).

      UNASSIGN <lf_vdata>.

      ls_relation = VALUE #( BASE ls_relation
                             otype = zif_mda_wrap_ins_infotype_dir=>gc_obj_type-orgunit
                             objid = lv_orgunit
                             rsign = zif_mda_wrap_ins_infotype_dir=>gc_obj_relationtype-top_down ).

      ls_hri1001 = VALUE #( sclas = zif_mda_wrap_ins_infotype_dir=>gc_obj_type-position
                            sobid = is_data-employeenumber ).

      ASSIGN ls_hri1001 TO <lf_vdata> CASTING TYPE c.

      et_iplog = VALUE #( BASE et_iplog
                      ( VALUE #( BASE CORRESPONDING #( ls_relation )
                        subty = zif_mda_wrap_ins_infotype_dir=>gc_top_down_subtype-organization_unit
                        vdata = <lf_vdata>
                        varyf = |{ zif_mda_wrap_ins_infotype_dir=>gc_obj_type-position } { is_data-employeenumber }| ) )
                       ).

      UNASSIGN: <lf_vdata>.
      CLEAR: ls_relation, ls_hri1001.

    ENDIF.

    IF iv_mode = 'I'.
***----------------------------------Prepare relationship Personnel Number---------------------------------***

      ls_relation = VALUE #( plvar = '01'
                             otype = zif_mda_wrap_ins_infotype_dir=>gc_obj_type-position
                             objid = is_data-employeenumber
                             infty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-relationship
                             istat = '1'
                             rsign = zif_mda_wrap_ins_infotype_dir=>gc_obj_relationtype-bottom_up
                             relat = zif_mda_wrap_ins_infotype_dir=>gc_obj_relation-person_number
                             begda = is_data-joiningdate
                             endda = is_data-endingdate
                            ).

      ls_hri1001 = VALUE #( sclas = zif_mda_wrap_ins_infotype_dir=>gc_obj_type-person
                            sobid = is_data-employeenumber ).

      ASSIGN ls_hri1001 TO <lf_vdata> CASTING TYPE c.

      et_iplog = VALUE #( BASE et_iplog
                      ( VALUE #( BASE CORRESPONDING #( ls_relation )
                        subty = zif_mda_wrap_ins_infotype_dir=>gc_bottom_up_subtype-person_number
                        vdata = <lf_vdata>
                        varyf = |{ zif_mda_wrap_ins_infotype_dir=>gc_obj_type-person } { is_data-employeenumber }| ) )
                       ).

      UNASSIGN <lf_vdata>.

      ls_relation = VALUE #( BASE ls_relation
                             otype = zif_mda_wrap_ins_infotype_dir=>gc_obj_type-person
                             objid = is_data-employeenumber
                             rsign = zif_mda_wrap_ins_infotype_dir=>gc_obj_relationtype-top_down ).

      ls_hri1001 = VALUE #( sclas = zif_mda_wrap_ins_infotype_dir=>gc_obj_type-position
                            sobid = is_data-employeenumber ).

      ASSIGN ls_hri1001 TO <lf_vdata> CASTING TYPE c.

      et_iplog = VALUE #( BASE et_iplog
                       ( VALUE #( BASE CORRESPONDING #( ls_relation )
                         subty = zif_mda_wrap_ins_infotype_dir=>gc_top_down_subtype-person_number
                         vdata = <lf_vdata>
                         varyf = |S { is_data-employeenumber }| ) )
                        ).

      UNASSIGN: <lf_vdata>.
      CLEAR: ls_relation, ls_hri1001.
    ENDIF.


***----------------------------------Prepare relationship Cost Center---------------------------------***

    IF iv_costcenter = abap_true.
      ls_relation = VALUE #( plvar = '01'
                             otype = zif_mda_wrap_ins_infotype_dir=>gc_obj_type-position
                             objid = is_data-employeenumber
                             infty = zif_mda_hcm_empl_infotyp_util=>gc_hcm_infotype-relationship
                             istat = '1'
                             rsign = zif_mda_wrap_ins_infotype_dir=>gc_obj_relationtype-bottom_up
                             relat = zif_mda_wrap_ins_infotype_dir=>gc_obj_relation-cost_center
                             begda = COND #( WHEN iv_mode = gc_posrel_mode-insert THEN is_data-joiningdate ELSE lv_current_date )
                             endda = is_data-endingdate
                            ).


      SELECT SINGLE FROM i_costcenter
      FIELDS controllingarea
      WHERE costcenter       = @is_data-costcenter
        AND companycode      = @is_data-companycode
        AND validityenddate >= @lv_current_date
        INTO @DATA(lv_controllingarea).
      IF sy-subrc = 0.

        ls_hri1001 = VALUE #( sclas = zif_mda_wrap_ins_infotype_dir=>gc_obj_type-costcenter
                              sobid = |{ is_data-costcenter }{ lv_controllingarea }| ).

        ASSIGN ls_hri1001 TO <lf_vdata> CASTING TYPE c.

        et_iplog = VALUE #( BASE et_iplog
                        ( VALUE #( BASE CORRESPONDING #( ls_relation )
                          subty = zif_mda_wrap_ins_infotype_dir=>gc_bottom_up_subtype-cost_center
                          vdata = <lf_vdata>
                          varyf = |{ zif_mda_wrap_ins_infotype_dir=>gc_obj_type-costcenter } { is_data-costcenter(8) }| ) )
                         ).

        UNASSIGN <lf_vdata>.
        CLEAR: ls_relation, ls_hri1001.
      ENDIF.
    ENDIF.

  ENDMETHOD.


  METHOD delimit_relationship.
*&---------------------------------------------------------------------*
*& Method DELIMIT_RELATIONSHIP                                         *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  25/08/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& Delimit relationship (HRP1001 table)
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 25/08/2025   Sharmaan F    DS4K904205  Defect 3-12221 IST 2         *
*&---------------------------------------------------------------------*

    DATA: lt_r_subtyp TYPE RANGE OF z_i_hcmobjectrelationship-hcmsubtype.

    DATA(lv_destination) = CONV string( 'NONE' ).
    DATA(lv_current_date) = cl_abap_context_info=>get_system_date( ).
    DATA(lv_delimit_date) = iv_delimit_date.

    IF iv_delimit_date IS INITIAL.
      RETURN.
    ENDIF.
*    ELSEIF lv_delimit_date < lv_current_date.
*      lv_delimit_date = lv_current_date.
*    ENDIF.

    IF iv_orgunit = abap_true.
      APPEND VALUE #( sign = 'I' option = 'EQ'
                      low = zif_mda_wrap_ins_infotype_dir=>gc_bottom_up_subtype-organization_unit
                    ) TO lt_r_subtyp.
    ENDIF.
    IF iv_costcenter = abap_true.
      APPEND VALUE #( sign = 'I' option = 'EQ'
                      low  = zif_mda_wrap_ins_infotype_dir=>gc_bottom_up_subtype-cost_center
                    ) TO lt_r_subtyp.
    ENDIF.
    IF iv_manager = abap_true.
      APPEND VALUE #( sign = 'I' option = 'EQ'
                      low = zif_mda_wrap_ins_infotype_dir=>gc_bottom_up_subtype-line_manager
                     ) TO lt_r_subtyp.
    ENDIF.

    IF lt_r_subtyp IS NOT INITIAL.
      SELECT * FROM z_i_hcmobjectrelationship
      WHERE hcmobjecttype = @zif_mda_wrap_ins_infotype_dir=>gc_obj_type-position
        AND hcmobjectid   = @iv_hcm_obid
        AND startdate    <= @lv_current_date
        AND enddate      >= @lv_current_date
        AND hcmsubtype   IN @lt_r_subtyp
        INTO TABLE @DATA(lt_objrel).
      IF sy-subrc = 0.

        DATA(lt_hri1001) = CORRESPONDING zif_mda_wrap_cut_inftype_1001e=>gtt_hri1001(
                                         lt_objrel MAPPING
                                         otype = hcmobjecttype
                                         objid = hcmobjectid
                                         plvar = hcmplanversion
                                         rsign = hcmobjectrelshpspecification
                                         relat = hcmobjectrelationship
                                         istat = hcmplanningstatus
                                         priox = hcmobjectrelationshippriority
                                         begda = startdate
                                         endda = enddate
                                         varyf = hcmvariationfield
                                         seqnr = hcmsequentialnumber
                                         infty = hcminfotype
                                         aedtm = lastchangeddate
                                         uname = lastchangedbyuser
                                         reasn = hcminfotyperecordreason
                                         histo = hcminfotyperecordishistorical
                                         itxnr = hcminfotypetextmodule
                                         sclas = hcmrelatedobjecttype
                                         sobid = hcmrelatedobjectid
                                         prozt = hcmobjrelshpwgtngpct
                                         ).

        "delimit relationship record
        zcl_mda_wfact_cut_inftyp_1001e=>create_instance( )->delimit_infotyp_1001(
          EXPORTING
            iv_gdate       = lv_delimit_date
            iv_histo       = space
            iv_vtask       = 'D'
            iv_commit_flg  = abap_true
            it_innnn       = lt_hri1001
            iv_destination = lv_destination
          IMPORTING
            ev_is_ok       = ev_is_ok
            es_return      = es_return
        ).
        IF ev_is_ok = abap_false.
          RETURN.
        ENDIF.

      ELSE.
        ev_no_rec = abap_true.
      ENDIF.
    ENDIF.


  ENDMETHOD.


  METHOD delete_relationship.
*&---------------------------------------------------------------------*
*& Method DELIMIT_RELATIONSHIP                                         *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  25/08/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& Delete relationship (HRP1001 table) when date is current date to
*& avoid data inconsistency before inserting new record with current date.
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 25/08/2025   Sharmaan F    DS4K904205  Defect 3-12221 IST 2         *
*&---------------------------------------------------------------------*

    DATA(lv_destination) = CONV string( 'NONE' ).
    DATA(lv_current_date) = cl_abap_context_info=>get_system_date( ).

    DATA: lt_r_subtyp TYPE RANGE OF z_i_hcmobjectrelationship-hcmsubtype.

    IF iv_orgunit = abap_true.
      APPEND VALUE #( sign = 'I' option = 'EQ'
                      low = zif_mda_wrap_ins_infotype_dir=>gc_bottom_up_subtype-organization_unit
                    ) TO lt_r_subtyp.
    ENDIF.
    IF iv_costcenter = abap_true.
      APPEND VALUE #( sign = 'I' option = 'EQ'
                      low  = zif_mda_wrap_ins_infotype_dir=>gc_bottom_up_subtype-cost_center
                    ) TO lt_r_subtyp.
    ENDIF.
    IF iv_manager = abap_true.
      APPEND VALUE #( sign = 'I' option = 'EQ'
                      low = zif_mda_wrap_ins_infotype_dir=>gc_bottom_up_subtype-line_manager
                     ) TO lt_r_subtyp.
    ENDIF.

    IF lt_r_subtyp IS NOT INITIAL.
      SELECT * FROM z_i_hcmobjectrelationship
      WHERE hcmobjecttype = @zif_mda_wrap_ins_infotype_dir=>gc_obj_type-position
        AND hcmobjectid   = @iv_hcm_obid
        AND startdate     = @lv_current_date
        AND hcmsubtype   IN @lt_r_subtyp
        INTO TABLE @DATA(lt_objrel).
      IF sy-subrc = 0.

        DATA(lt_hri1001) = CORRESPONDING zif_mda_wrap_cut_inftype_1001e=>gtt_hri1001(
                                         lt_objrel MAPPING
                                         otype = hcmobjecttype
                                         objid = hcmobjectid
                                         plvar = hcmplanversion
                                         rsign = hcmobjectrelshpspecification
                                         relat = hcmobjectrelationship
                                         istat = hcmplanningstatus
                                         priox = hcmobjectrelationshippriority
                                         begda = startdate
                                         endda = enddate
                                         varyf = hcmvariationfield
                                         seqnr = hcmsequentialnumber
                                         infty = hcminfotype
                                         aedtm = lastchangeddate
                                         uname = lastchangedbyuser
                                         reasn = hcminfotyperecordreason
                                         histo = hcminfotyperecordishistorical
                                         itxnr = hcminfotypetextmodule
                                         sclas = hcmrelatedobjecttype
                                         sobid = hcmrelatedobjectid
                                         prozt = hcmobjrelshpwgtngpct
                                         ).

        "delete relationship record
        zcl_mda_wfact_del_inftyp_1001e=>create_instance( )->delete_infotyp_1001(
          EXPORTING
            iv_vtask       = 'D'
            iv_commit_flg  = abap_true
            it_innnn       = lt_hri1001
            iv_destination = lv_destination
          IMPORTING
            ev_is_ok       = ev_is_ok
            es_return      = es_return
        ).
        IF ev_is_ok = abap_false.
          RETURN.
        ENDIF.

      ELSE.
        ev_no_rec = abap_true.
      ENDIF.
    ENDIF.

  ENDMETHOD.


  METHOD get_param_data.

    CONSTANTS: BEGIN OF lc_sysid,
                 development TYPE sy-sysid VALUE 'DS4',
                 quality     TYPE sy-sysid VALUE 'QS4',
                 production  TYPE sy-sysid VALUE 'PS4',
               END OF lc_sysid.

    "read parameter table
    SELECT FROM z_i_ca_parameter
      FIELDS actioncode, propname1, propertyval1, propname2, propertyval2, propname3, propertyval3
      WHERE ricefid = @zcl_atg_mdm_constants=>gc_i0043_wricef
      INTO TABLE @DATA(lt_parameter).
    IF sy-subrc = 0.
      LOOP AT lt_parameter INTO DATA(ls_parameter).

        CASE ls_parameter-actioncode.
          WHEN zcl_atg_mdm_constants=>gc_i0043_action-hireemployee.
            CASE ls_parameter-propname1.
              WHEN zcl_atg_mdm_constants=>gc_i0043_property-cutoffdate.
                rs_data-cutoff_date = CONV #( ls_parameter-propertyval1 ).
              WHEN OTHERS.
            ENDCASE.

             CASE ls_parameter-propname2.
              WHEN zcl_atg_mdm_constants=>gc_i0043_property-dateofbirth.
                gv_dob = CONV #( ls_parameter-propertyval2 ).
              WHEN OTHERS.
             ENDCASE.


          WHEN zcl_atg_mdm_constants=>gc_i0043_action-optional.
            CASE ls_parameter-propname1.
              WHEN zcl_atg_mdm_constants=>gc_i0043_property-fieldname.
                APPEND ls_parameter-propertyval1 TO rs_data-optional_fields.
              WHEN OTHERS.
            ENDCASE.

          WHEN zcl_atg_mdm_constants=>gc_i0043_action-email.
            CASE ls_parameter-propname1.
              WHEN zcl_atg_mdm_constants=>gc_i0043_property-distributionlist.
                rs_data-distribution_list = CONV #( ls_parameter-propertyval1 ).

              WHEN OTHERS.
            ENDCASE.

          WHEN 'SENDER_EMAIL'.
            rs_data-sender_email = SWITCH #( sy-sysid
                                     WHEN lc_sysid-development THEN ls_parameter-propertyval1
                                     WHEN lc_sysid-quality     THEN ls_parameter-propertyval2
                                     WHEN lc_sysid-production  THEN ls_parameter-propertyval3
                                     ELSE '').

          WHEN OTHERS.
        ENDCASE.

      ENDLOOP.
    ENDIF.

  ENDMETHOD.
ENDCLASS.
