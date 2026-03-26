*&---------------------------------------------------------------------*
*& Title        :  ATG-FS-MDM_MDA-E-E0008_Material master sales data   *
*&                 screen enhancement for Ounass and ATI               *
*& Date         :  27/08/2025                                          *
*& Author       :  Raghuram Mahendran(TM6953)                          *
*& Details      :  Upload UDA ID, Value ID and Material Assignment     *
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer       Request #     Description             *
*&---------------------------------------------------------------------*
*& 08/27/2025   TM6953           DS4K903887    DEV:MDA-E-E0008:Material*
*&                                               master for UDA R2     *
*&---------------------------------------------------------------------*
CLASS zcl_mda_uda_data_upld_util DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_mda_uda_data_upld_util.

    TYPES: BEGIN OF gty_uda_logs,
             udaid            TYPE n LENGTH 6,
             udaid_text       TYPE c LENGTH 60,
             uda_valueid      TYPE n LENGTH 6,
             uda_valueid_text TYPE c LENGTH 60,
             uda_type         TYPE c LENGTH 10,
             status           TYPE c LENGTH 100,
           END OF gty_uda_logs.

    TYPES: BEGIN OF gty_mat_asgn_logs,
             material     TYPE matnr,
             material_var TYPE matnr,
             sales_org    TYPE vkorg,
             dist_channel TYPE vtweg,
             plant        TYPE werks_d,
             uda_id       TYPE n LENGTH 6,
             uda_value_id TYPE n LENGTH 6,
             uda_id_text  TYPE c LENGTH 60,
             status       TYPE c LENGTH 100,
           END OF gty_mat_asgn_logs.

    TYPES: BEGIN OF gty_uda_del_logs,
             udaid            TYPE n LENGTH 6,
             udaid_text       TYPE c LENGTH 60,
             uda_valueid      TYPE n LENGTH 6,
             uda_valueid_text TYPE c LENGTH 60,
             status           TYPE c LENGTH 100,
           END OF gty_uda_del_logs.

    TYPES: BEGIN OF gty_mat_asgn_del_logs,
             material     TYPE matnr,
             material_var TYPE matnr,
             plant        TYPE werks_d,
             uda_id       TYPE n LENGTH 6,
             uda_value_id TYPE n LENGTH 6,
             uda_id_text  TYPE c LENGTH 60,
             status       TYPE c LENGTH 100,
           END OF gty_mat_asgn_del_logs.

    TYPES gt_uda_logs          TYPE TABLE OF gty_uda_logs.
    TYPES gt_mat_asgn_logs     TYPE TABLE OF gty_mat_asgn_logs.
    TYPES gt_uda_del_logs      TYPE TABLE OF gty_uda_del_logs.
    TYPES gt_mat_asgn_del_logs TYPE TABLE OF gty_mat_asgn_del_logs.
    TYPES gt_uda_details       TYPE TABLE OF z_i_mda_uda_id_details.
    TYPES gt_parameters        TYPE TABLE OF z_i_ca_parameter.

    CLASS-METHODS get_instance RETURNING VALUE(ro_instance) TYPE REF TO zif_mda_uda_data_upld_util.
    CLASS-DATA gv_string TYPE string.
  PROTECTED SECTION.

  PRIVATE SECTION.
    CLASS-DATA go_uda_instance TYPE REF TO zif_mda_uda_data_upld_util.

    METHODS upload_uda_details IMPORTING it_uda_id               TYPE zif_mda_uda_data_upld_util=>gt_uda_id_upload
                                         is_uda_details          TYPE z_i_mda_uda_data_upload
                               EXPORTING ev_log_base64           TYPE xstring
                                         ev_uda_table_upd_status TYPE string.

    METHODS delete_uda_details IMPORTING it_uda_id               TYPE zif_mda_uda_data_upld_util=>gt_uda_id_upload
                                         is_uda_details          TYPE z_i_mda_uda_data_upload
                               EXPORTING ev_log_base64           TYPE xstring
                                         ev_uda_table_upd_status TYPE string
                                         ev_no_data_exist        TYPE string.

    METHODS upload_mat_assign IMPORTING it_mat_details          TYPE zif_mda_uda_data_upld_util=>gt_uda_assignment_upload
                                        is_uda_details          TYPE z_i_mda_uda_data_upload
                              EXPORTING ev_log_base64           TYPE xstring
                                        ev_uda_table_upd_status TYPE string.

    METHODS delete_mat_assign IMPORTING it_mat_details          TYPE zif_mda_uda_data_upld_util=>gt_uda_assignment_delete
                                        is_uda_details          TYPE z_i_mda_uda_data_upload
                              EXPORTING ev_log_base64           TYPE xstring
                                        ev_uda_table_upd_status TYPE string
                                        ev_no_data_exist        TYPE string.

    METHODS prepare_base64_udaid IMPORTING it_uda_logs      TYPE gt_uda_logs
                                 RETURNING VALUE(rv_base64) TYPE xstring.

    METHODS prepare_base64_udaid_del IMPORTING it_uda_logs      TYPE gt_uda_del_logs
                                     RETURNING VALUE(rv_base64) TYPE xstring.

    METHODS prepare_base64_mat_asgn IMPORTING it_uda_logs      TYPE gt_mat_asgn_logs
                                    RETURNING VALUE(rv_base64) TYPE xstring.

    METHODS prepare_base64_mat_del IMPORTING it_uda_logs      TYPE gt_mat_asgn_del_logs
                                   RETURNING VALUE(rv_base64) TYPE xstring.

    METHODS prepare_uda_update IMPORTING is_uda_upload     TYPE zif_mda_uda_data_upld_util=>gty_uda_id_upload
                                         iv_classification TYPE zif_mda_uda_data_upld_util=>gty_classification
                                         it_uda_id_exist   TYPE gt_uda_details
                               CHANGING  ct_uda_id         TYPE zmda_uda_id_t
                                         ct_value_id       TYPE zmda_uda_value_id_t
                                         cv_uda_id         TYPE zif_mda_uda_data_upld_util=>gty_uda_id_upload-udaid
                                         cv_value_id       TYPE zif_mda_uda_data_upld_util=>gty_uda_id_upload-uda_valueid.

    METHODS prepare_uda_mat_automation IMPORTING is_mat_assign     TYPE zmda_uda_mat_asign_s
                                                 it_parameters     TYPE gt_parameters
                                                 iv_classification TYPE zif_mda_uda_data_upld_util=>gty_classification
                                       CHANGING  ct_mat_assign     TYPE  zmda_uda_mat_asign_t.

    METHODS fetch_product_hierarchy IMPORTING iv_product            TYPE matnr
                                              iv_sales_org          TYPE vkorg
                                              iv_dist_chnl          TYPE vtweg
                                              is_parameter          TYPE z_i_ca_parameter
                                    RETURNING VALUE(rv_description) TYPE char60.

ENDCLASS.



CLASS zcl_mda_uda_data_upld_util IMPLEMENTATION.
  METHOD zif_mda_uda_data_upld_util~get_uda_assignment.
    " Fetch the Generic Material details.
    SELECT * FROM z_i_mda_mat_uda_assignment
      WHERE material          IN @ir_material
        AND udaid             IN @ir_uda_id
        AND udaclassification  = @iv_classification
      ORDER BY (iv_orderby)
      INTO TABLE @DATA(lt_mat_assign).
    IF sy-subrc IS NOT INITIAL.

      " If Generic Material does not exist, then fetch the Variant Material details.
      SELECT * FROM z_i_mda_mat_uda_assignment
        WHERE materialvariant   IN @ir_material
          AND udaid             IN @ir_uda_id
          AND udaclassification  = @iv_classification
        ORDER BY (iv_orderby)
        INTO TABLE @lt_mat_assign.
      IF sy-subrc IS NOT INITIAL.
        RETURN.
      ENDIF.
    ENDIF.

    IF lt_mat_assign IS NOT INITIAL.
      SELECT * FROM z_i_mda_uda_id_details
        FOR ALL ENTRIES IN @lt_mat_assign
        WHERE udaid             = @lt_mat_assign-UdaId
          AND udaclassification = @iv_classification
        INTO TABLE @DATA(lt_uda_id).
    ENDIF.

    DATA(lv_classificaiton) = to_upper( iv_classification ).
    SELECT ricefid,
           actioncode,
           propseq,
           propname1,
           propertyval1,
           propname2,
           propertyval2
      FROM z_i_ca_parameter
      WHERE ricefid      = 'MDA-E-E0008'
        AND propname2    = 'ATI_OUNASS_ALL'
        AND propertyval2 = @lv_classificaiton
      INTO TABLE @DATA(lt_paramter).

    LOOP AT lt_mat_assign INTO DATA(ls_mat_assign).

      IF lt_paramter IS NOT INITIAL.
        IF NOT line_exists( lt_paramter[ propname1    = 'VKORG'
                                         propertyval1 = ls_mat_assign-salesorg ] ).
          CONTINUE.
        ENDIF.

        IF NOT line_exists( lt_paramter[ propname1    = 'VKWEG'
                                         propertyval1 = ls_mat_assign-distributionchnl ] ).
          CONTINUE.
        ENDIF.
      ENDIF.

      APPEND VALUE #( material     = ls_mat_assign-material
                      material_var = ls_mat_assign-materialvariant
                      sales_org    = ls_mat_assign-salesorg
                      dist_channel = ls_mat_assign-distributionchnl
                      plant        = ls_mat_assign-plant
                      uda_id       = ls_mat_assign-udaid
                      uda_value_id = ls_mat_assign-valueid
                      uda_id_text  = ls_mat_assign-udaidtext
                      uda_class    = ls_mat_assign-udaclassification
                      uda_type     = VALUE #( lt_uda_id[ udaid = ls_mat_assign-udaid ]-UdaTypeDetails OPTIONAL )
                      userid       = COND #( WHEN ls_mat_assign-lastchangedby IS NOT INITIAL
                                             THEN ls_mat_assign-lastchangedby
                                             ELSE ls_mat_assign-createdby )
                      change_date  = COND #( WHEN ls_mat_assign-lastchangedat IS NOT INITIAL
                                             THEN ls_mat_assign-lastchangedat
                                             ELSE ls_mat_assign-createdat )  ) TO rt_uda_assignment.
    ENDLOOP.
  ENDMETHOD.

  METHOD zif_mda_uda_data_upld_util~get_uda_id_details.
    SELECT * FROM z_i_mda_uda_id_details
      WHERE udaid             IN @ir_uda_id
        AND udaclassification  = @iv_classification
      ORDER BY (iv_orderby)
      INTO TABLE @DATA(lt_uda_id).
    IF sy-subrc IS NOT INITIAL.
      RETURN.
    ENDIF.

    rt_uda_ids = VALUE #( FOR ls_uda_id IN lt_uda_id
                          ( udaid              = ls_uda_id-udaid
                            udaid_text         = ls_uda_id-udaidtext
                            uda_valueid        = ls_uda_id-valudid
                            uda_valueid_text   = ls_uda_id-valueidtext
                            uda_type           = ls_uda_id-UdaTypeDetails
                            uda_classification = ls_uda_id-UdaClassification
                            userid             = COND #( WHEN ls_uda_id-lastchangedby IS NOT INITIAL
                                                         THEN ls_uda_id-lastchangedby
                                                         ELSE ls_uda_id-createdby )
                            change_date        = COND #( WHEN ls_uda_id-lastchangedat IS NOT INITIAL
                                                         THEN ls_uda_id-lastchangedat
                                                         ELSE ls_uda_id-createdat ) ) ).
  ENDMETHOD.

  METHOD get_instance.
    ro_instance = COND #( WHEN go_uda_instance IS NOT INITIAL
                          THEN go_uda_instance
                          ELSE NEW zcl_mda_uda_data_upld_util( ) ).
    go_uda_instance =  ro_instance.
  ENDMETHOD.

  METHOD upload_uda_details.
    DATA lt_uda_logs         TYPE gt_uda_logs.
    DATA lt_uda_id_upd       TYPE zmda_uda_id_t.
    DATA lt_uda_value_id_upd TYPE zmda_uda_value_id_t.
    DATA lv_uda_value_id     TYPE n LENGTH 6.

    DATA(ls_uda_details) = is_uda_details.
    ls_uda_details-classification = to_upper( is_uda_details-classification ).

    " Get the latest Value id
    SELECT SINGLE MAX( udaid ) FROM z_i_mda_uda_id_details
      INTO @DATA(lv_uda_id).
    IF sy-subrc IS NOT INITIAL OR lv_uda_id = 0.
      lv_uda_id = 1.
    ELSE.
      lv_uda_id += 1.
    ENDIF.

    IF ls_uda_details-classification <> 'ALL'.
      SELECT * FROM z_i_mda_uda_id_details
        WHERE udaclassification = @ls_uda_details-classification
        INTO TABLE @DATA(lt_uda_id).

      SELECT * FROM z_i_mda_uda_id_details
        WHERE udaclassification = 'ALL'
        APPENDING TABLE @lt_uda_id.
    ELSE.
      SELECT * FROM z_i_mda_uda_id_details
        WHERE udaclassification = @ls_uda_details-classification
        INTO TABLE @lt_uda_id.
    ENDIF.

    IF lt_uda_id IS NOT INITIAL.
      LOOP AT lt_uda_id ASSIGNING FIELD-SYMBOL(<lfs_uda_id>).
        <lfs_uda_id>-udaidtext   = to_upper( <lfs_uda_id>-udaidtext ).
        <lfs_uda_id>-valueidtext = to_upper( <lfs_uda_id>-valueidtext ).
      ENDLOOP.
    ENDIF.

    DATA(lt_uda_id_tmp) = it_uda_id.
    SORT lt_uda_id_tmp BY udaid_text
                          uda_valueid_text.
    LOOP AT lt_uda_id_tmp INTO DATA(ls_uda_ids) GROUP BY ( udaid_text = ls_uda_ids-udaid_text ) INTO DATA(ls_uda_id_grp).

      lv_uda_value_id = 1.
      LOOP AT GROUP ls_uda_id_grp INTO DATA(ls_uda_id).

        " Capture the date before removing special characters
        ls_uda_id-uda_type = to_upper( ls_uda_id-uda_type ).
        IF ls_uda_id-uda_type = 'DATE'.
          DATA(lv_value_date) = ls_uda_id-uda_valueid_text.
        ENDIF.

        " Convert to upper case for validation.
        DATA(lv_uda_id_text) = ls_uda_id-udaid_text.
        DATA(lv_uda_value_id_text) = ls_uda_id-uda_valueid_text.
        lv_uda_id_text       = to_upper( lv_uda_id_text ).
        lv_uda_value_id_text = to_upper( lv_uda_value_id_text ).

        DATA(ls_uda_id_txt) = VALUE #( lt_uda_id[ udaidtext = lv_uda_id_text ] OPTIONAL ).
        IF ls_uda_id_txt-udaidtext = lv_uda_id_text.
          ls_uda_id-udaid      = ls_uda_id_txt-udaid.
        ENDIF.

        IF ls_uda_id-uda_type <> 'TEXT' AND ls_uda_id-uda_type <> 'LIST VALUE' AND ls_uda_id-uda_type <> 'DATE'.
          APPEND VALUE #( udaid            = ls_uda_id-udaid
                          udaid_text       = ls_uda_id-udaid_text
                          uda_valueid      = ls_uda_id-uda_valueid
                          uda_valueid_text = ls_uda_id-uda_valueid_text
                          uda_type         = ls_uda_id-uda_type
                          status           = |Invalid UDA Type '{ ls_uda_id-uda_type }'.| &&
                                             |Allowed types: 'LIST VALUE' & 'DATE' & 'TEXT' | )
                 TO lt_uda_logs.
          CLEAR: ls_uda_id,
                 lv_uda_id_text,
                 lv_uda_value_id_text,
                 ls_uda_id_txt,
                 lv_value_date.
          CONTINUE.
        ENDIF.

        " Value ID will not be created for UDA Type - TEXT
        IF ls_uda_id-uda_type <> 'TEXT'.

          " If Value ID text only provided and exist in DB, update the entry.
          IF ls_uda_id-uda_valueid IS INITIAL.
            DATA(ls_value_id_txt) = VALUE #( lt_uda_id[ udaidtext   = lv_uda_id_text
                                                        valueidtext = lv_uda_value_id_text ] OPTIONAL ).
            IF ls_value_id_txt-valueidtext = lv_uda_value_id_text.
              ls_uda_id-uda_valueid      = ls_value_id_txt-valudid.
            ENDIF.
          ELSE.

            " If Value ID provided and exist in DB, update the Value ID Text.
            ls_value_id_txt = VALUE #( lt_uda_id[ udaid   = ls_uda_id-udaid
                                                  valudid = ls_uda_id-uda_valueid ] OPTIONAL ).
            IF ls_value_id_txt IS NOT INITIAL.
              ls_uda_id-uda_valueid = ls_value_id_txt-valudid.
            ENDIF.
          ENDIF.
        ENDIF.

        " Prepare Table Update
*        ls_uda_id-udaid_text       = lv_uda_id_text.
        ls_uda_id-uda_valueid_text = COND #( WHEN ls_uda_id-uda_type = 'DATE'
                                             THEN lv_value_date
                                             ELSE ls_uda_id-uda_valueid_text ). "lv_uda_value_id_text ).

        " Check if same UDA Text and Value Text exist multiple times in the upload file.
        DATA(lv_uda_text_exist) = VALUE #( lt_uda_id_upd[ zudaid_text = ls_uda_id-udaid_text ]
                                           OPTIONAL ).

        DATA(lv_value_text_exist) = VALUE #( lt_uda_value_id_upd[ zudaid    = lv_uda_text_exist-zudaid
                                                                  zuda_text = ls_uda_id-uda_valueid_text ]-zuda_text
                                             OPTIONAL ).

        " If exist, trigger error log.
        IF ls_uda_id-uda_type = 'TEXT' AND lv_uda_text_exist-zudaid_text IS NOT INITIAL.
          APPEND VALUE #( udaid            = ls_uda_id-udaid
                          udaid_text       = ls_uda_id-udaid_text
                          uda_valueid      = ls_uda_id-uda_valueid
                          uda_valueid_text = ls_uda_id-uda_valueid_text
                          uda_type         = ls_uda_id-uda_type
                          status           = |Duplicate Value found for UDA Text "{ ls_uda_id-udaid_text }"| )
                 TO lt_uda_logs.
          CLEAR: ls_uda_id,
                 lv_uda_id_text,
                 lv_uda_value_id_text,
                 ls_uda_id_txt,
                 ls_value_id_txt,
                 lv_value_date,
                 lv_uda_text_exist,
                 lv_value_text_exist.
          CONTINUE.

        ELSEIF lv_value_text_exist IS NOT INITIAL.
          APPEND VALUE #( udaid            = ls_uda_id-udaid
                          udaid_text       = ls_uda_id-udaid_text
                          uda_valueid      = ls_uda_id-uda_valueid
                          uda_valueid_text = ls_uda_id-uda_valueid_text
                          uda_type         = ls_uda_id-uda_type
                          status           = |Duplicate Value found for UDA Text "{ ls_uda_id-udaid_text }" | &&
                                             |and Value Text "{ ls_uda_id-uda_valueid_text }"| )
                 TO lt_uda_logs.
          CLEAR: ls_uda_id,
                 lv_uda_id_text,
                 lv_uda_value_id_text,
                 ls_uda_id_txt,
                 ls_value_id_txt,
                 lv_value_date,
                 lv_uda_text_exist,
                 lv_value_text_exist.
          CONTINUE.
        ENDIF.

        prepare_uda_update( EXPORTING is_uda_upload     = ls_uda_id
                                      iv_classification = ls_uda_details-classification
                                      it_uda_id_exist   = lt_uda_id
                            CHANGING  ct_uda_id         = lt_uda_id_upd
                                      ct_value_id       = lt_uda_value_id_upd
                                      cv_uda_id         = lv_uda_id
                                      cv_value_id       = lv_uda_value_id ).
        CLEAR: ls_uda_id,
               lv_uda_id_text,
               lv_uda_value_id_text,
               ls_uda_id_txt,
               ls_value_id_txt,
               lv_value_date,
               lv_uda_text_exist,
               lv_value_text_exist.
      ENDLOOP.

      CLEAR: ls_uda_ids,
             ls_uda_id_grp.
    ENDLOOP.

    " Convert logs into base64
    IF lt_uda_logs IS NOT INITIAL.
      ev_log_base64 = prepare_base64_udaid( lt_uda_logs ).
      RETURN.
    ENDIF.

    " UDA Table Update
    DATA(lo_uda_excel_inst) = zcl_mda_uda_excel_util=>get_instance( ).
    ev_uda_table_upd_status = lo_uda_excel_inst->uda_table_update( it_uda_id   = lt_uda_id_upd
                                                                   it_value_id = lt_uda_value_id_upd ).
  ENDMETHOD.

  METHOD prepare_uda_update.
    GET TIME STAMP FIELD DATA(lv_utc_tstmp).
    DATA(ls_uda_id) = VALUE #( ct_uda_id[ zudaid_text        = is_uda_upload-udaid_text
                                          uda_type_details   = is_uda_upload-uda_type
                                          uda_classification = iv_classification ] OPTIONAL ).
    IF ls_uda_id IS INITIAL.
      IF is_uda_upload-udaid IS NOT INITIAL.
        DATA(ls_uda_details) = VALUE #( it_uda_id_exist[ udaid = is_uda_upload-udaid ] OPTIONAL ).
        APPEND VALUE #( zudaid             = is_uda_upload-udaid
                        zudaid_text        = is_uda_upload-udaid_text
                        uda_type_details   = is_uda_upload-uda_type
                        uda_classification = iv_classification
                        created_by         = ls_uda_details-createdby
                        created_at         = ls_uda_details-createdat
                        last_changed_by    = sy-uname
                        last_changed_at    = lv_utc_tstmp ) TO ct_uda_id.
      ELSE.
        APPEND VALUE #( zudaid             = cv_uda_id
                        zudaid_text        = is_uda_upload-udaid_text
                        uda_type_details   = is_uda_upload-uda_type
                        uda_classification = iv_classification
                        created_by         = sy-uname
                        created_at         = lv_utc_tstmp ) TO ct_uda_id.
      ENDIF.
      " Increment the UDA ID counter.
      IF is_uda_upload-udaid IS INITIAL.
        ls_uda_id-zudaid = cv_uda_id.
        cv_uda_id += 1.
      ELSE.
        ls_uda_id-zudaid = is_uda_upload-udaid.
      ENDIF.
    ENDIF.

    IF is_uda_upload-uda_type <> 'TEXT'.

      DATA(lt_uda_id_exist) = it_uda_id_exist.
      SORT lt_uda_id_exist BY valudid ASCENDING.
      LOOP AT lt_uda_id_exist INTO ls_uda_details WHERE udaid = ls_uda_id-zudaid.
        IF is_uda_upload-uda_valueid IS INITIAL AND ls_uda_details-valudid = cv_value_id.
          cv_value_id += 1.
        ENDIF.
      ENDLOOP.

      IF is_uda_upload-uda_valueid IS NOT INITIAL.
        APPEND VALUE #( zudaid          = ls_uda_id-zudaid
                        zuda_valueid    = is_uda_upload-uda_valueid
                        zuda_text       = is_uda_upload-uda_valueid_text
                        created_by      = ls_uda_details-createdby
                        created_at      = ls_uda_details-createdat
                        last_changed_by = sy-uname
                        last_changed_at = lv_utc_tstmp ) TO ct_value_id.
      ELSE.
        APPEND VALUE #( zudaid       = ls_uda_id-zudaid
                        zuda_valueid = cv_value_id
                        zuda_text    = is_uda_upload-uda_valueid_text
                        created_by   = sy-uname
                        created_at   = lv_utc_tstmp ) TO ct_value_id.
      ENDIF.
      IF is_uda_upload-uda_valueid IS INITIAL.
        cv_value_id += 1.
      ENDIF.
    ENDIF.

    CLEAR ls_uda_id-zudaid.
  ENDMETHOD.

  METHOD zif_mda_uda_data_upld_util~create_uda.
    TYPES: BEGIN OF lty_index_map,
             index      TYPE i,
             abap_field TYPE string,
           END OF lty_index_map.
    TYPES lt_index_map TYPE STANDARD TABLE OF lty_index_map WITH EMPTY KEY.

    DATA lt_uda_id_create  TYPE zif_mda_uda_data_upld_util=>gt_uda_id_upload.
    DATA lt_mat_asn_create TYPE zif_mda_uda_data_upld_util=>gt_uda_assignment_upload.
    DATA lt_index_map      TYPE lt_index_map.

    DATA lv_matnr          TYPE c LENGTH 18.
    DATA lv_uda_id         TYPE n LENGTH 6.

    DATA lo_data           TYPE REF TO data.
    FIELD-SYMBOLS <lt_worksheet> TYPE INDEX TABLE.
    FIELD-SYMBOLS <fs_cell>      TYPE any.
    FIELD-SYMBOLS <fs_target>    TYPE any.

    DATA(lo_excel_util) = zcl_mda_uda_excel_util=>get_instance( ).
    lo_excel_util->decode_base64_xstring( EXPORTING iv_base64   = ls_upload_details-content
                                          CHANGING  co_xcel_ref = lo_data ).

    ASSIGN lo_data->* TO <lt_worksheet>.
    IF ls_upload_details-udacreate = abap_true.

      " UDA Structure
      lt_index_map = VALUE #( ( index      = 1 abap_field = 'UDAID' )
                              ( index      = 2 abap_field = 'UDAID_TEXT' )
                              ( index      = 3 abap_field = 'UDA_VALUEID' )
                              ( index      = 4 abap_field = 'UDA_VALUEID_TEXT' )
                              ( index      = 5 abap_field = 'UDA_TYPE' ) ).

      " Process data rows
      LOOP AT <lt_worksheet> FROM 2 ASSIGNING FIELD-SYMBOL(<fs_row>).
        APPEND INITIAL LINE TO lt_uda_id_create ASSIGNING FIELD-SYMBOL(<fs_struct>).
        LOOP AT lt_index_map INTO DATA(ls_index_map).
          ASSIGN COMPONENT ls_index_map-index OF STRUCTURE <fs_row> TO <fs_cell>.
          IF sy-subrc <> 0.
            CONTINUE.
          ENDIF.

          ASSIGN COMPONENT ls_index_map-abap_field OF STRUCTURE <fs_struct> TO <fs_target>.
          IF sy-subrc <> 0.
            CONTINUE.
          ENDIF.

          IF ls_index_map-abap_field = 'UDAID' OR ls_index_map-abap_field = 'UDA_VALUEID'.
            lv_uda_id = <fs_cell>.
            lv_uda_id = |{ lv_uda_id ALPHA = IN }|.
            <fs_cell> = lv_uda_id.
          ENDIF.
          <fs_target> = <fs_cell>.
        ENDLOOP.
      ENDLOOP.

      " Upload the UI and Value ID. Capture logs if any master data issue
      upload_uda_details( EXPORTING it_uda_id               = lt_uda_id_create
                                    is_uda_details          = ls_upload_details
                          IMPORTING ev_log_base64           = ev_log_base64
                                    ev_uda_table_upd_status = ev_uda_table_upd_status ).
    ELSE.

      " Material Structure
      lt_index_map = VALUE #( ( index      = 1 abap_field = 'MATERIAL' )
                              ( index      = 2 abap_field = 'MATERIAL_VAR' )
                              ( index      = 3 abap_field = 'SALES_ORG' )
                              ( index      = 4 abap_field = 'DIST_CHANNEL' )
                              ( index      = 5 abap_field = 'PLANT' )
                              ( index      = 6 abap_field = 'UDA_ID' )
                              ( index      = 7 abap_field = 'UDA_VALUE_ID' )
                              ( index      = 8 abap_field = 'UDA_ID_TEXT' ) ).

      " Process data rows
      LOOP AT <lt_worksheet> FROM 2 ASSIGNING <fs_row>.
        APPEND INITIAL LINE TO lt_mat_asn_create ASSIGNING FIELD-SYMBOL(<fs_struct_mat>).
        LOOP AT lt_index_map INTO ls_index_map.
          ASSIGN COMPONENT ls_index_map-index OF STRUCTURE <fs_row> TO <fs_cell>.
          IF sy-subrc <> 0.
            CONTINUE.
          ENDIF.

          ASSIGN COMPONENT ls_index_map-abap_field OF STRUCTURE <fs_struct_mat> TO <fs_target>.
          IF sy-subrc <> 0.
            CONTINUE.
          ENDIF.

          IF ls_index_map-abap_field = 'MATERIAL' OR ls_index_map-abap_field = 'MATERIAL_VAR'.
            lv_matnr  = <fs_cell>.
            lv_matnr  = |{ lv_matnr ALPHA = IN } |.
            <fs_cell> = lv_matnr.
          ELSEIF ls_index_map-abap_field = 'UDA_ID' OR ls_index_map-abap_field = 'UDA_VALUE_ID'.
            lv_uda_id = <fs_cell>.
            lv_uda_id = |{ lv_uda_id ALPHA = IN }|.
            <fs_cell> = lv_uda_id.
          ENDIF.
          <fs_target> = <fs_cell>.
        ENDLOOP.
      ENDLOOP.

      DELETE lt_mat_asn_create WHERE material IS INITIAL AND material_var IS INITIAL.
      " Upload Material Assignment
      upload_mat_assign( EXPORTING it_mat_details          = lt_mat_asn_create
                                   is_uda_details          = ls_upload_details
                         IMPORTING ev_log_base64           = ev_log_base64
                                   ev_uda_table_upd_status = ev_uda_table_upd_status ).
    ENDIF.
  ENDMETHOD.

  METHOD upload_mat_assign.
    DATA lt_uda_logs       TYPE gt_mat_asgn_logs.
    DATA lt_mat_assign     TYPE zmda_uda_mat_asign_t.
    DATA ls_mat_assign     TYPE zmda_uda_mat_asign_s.

    DATA lv_classification TYPE c LENGTH 10.

    IF it_mat_details IS INITIAL.
      RETURN.
    ENDIF.

    GET TIME STAMP FIELD DATA(lv_utc_tstmp).
    " Fetch the Generic Material details
    SELECT product,
           productcategory,
           crossplantconfigurableproduct
      FROM i_product
      FOR ALL ENTRIES IN @it_mat_details
      WHERE product = @it_mat_details-material
      INTO TABLE @DATA(lt_genric_mat).
    IF sy-subrc IS INITIAL.
      SELECT product,
             productcategory,
             crossplantconfigurableproduct
        FROM i_product
        FOR ALL ENTRIES IN @lt_genric_mat
        WHERE crossplantconfigurableproduct = @lt_genric_mat-product
        INTO TABLE @DATA(lt_genric_variant_mat).
    ENDIF.

    " Fetch the Variant Material details
    SELECT product,
           productcategory,
           crossplantconfigurableproduct
      FROM i_product
      FOR ALL ENTRIES IN @it_mat_details
      WHERE product = @it_mat_details-material_var
      INTO TABLE @DATA(lt_variant_mat).

    " Fetch the UDA Id
    SELECT * FROM z_i_mda_uda_id_details
      FOR ALL ENTRIES IN @it_mat_details
      WHERE udaid = @it_mat_details-uda_id
      INTO TABLE @DATA(lt_uda_ids).

    " Fetch the existing Material assignment details.
    lv_classification = to_upper( is_uda_details-classification ).
    SELECT * FROM z_i_mda_mat_uda_assignment
      FOR ALL ENTRIES IN @it_mat_details
      WHERE material          = @it_mat_details-material
        AND udaclassification = @lv_classification
      INTO TABLE @DATA(lt_mat_assign_db).

    " Fetch the Plant details.
    SELECT plant,
           salesorganization,
           distributionchannel
      FROM i_plant
      FOR ALL ENTRIES IN @it_mat_details
      WHERE plant = @it_mat_details-plant
      INTO TABLE @DATA(lt_plant_details).

    SELECT * FROM z_i_ca_parameter
      WHERE ricefid       = 'MDA-E-E0008'
        AND actioncode   IN ( 'VALIDATION_SALES_ORG' , 'VALIDATION_DISTRIBUTION_CHNL' , 'UDA_AUTO_DERIVATION_RULE' )
        AND propname2     = 'ATI_OUNASS_ALL'
        AND propertyval2  = @lv_classification
      INTO TABLE @DATA(lt_paramter).

    LOOP AT it_mat_details INTO DATA(ls_mat_details).

      DATA(ls_material) = VALUE #( lt_genric_mat[ product = ls_mat_details-material ] OPTIONAL ).

      " Validate Generic Material Exist in system
      IF ls_mat_details-material IS NOT INITIAL AND ls_material-product IS INITIAL.
        APPEND VALUE #( material     = ls_mat_details-material
                        material_var = ls_mat_details-material_var
                        sales_org    = ls_mat_details-sales_org
                        dist_channel = ls_mat_details-dist_channel
                        plant        = ls_mat_details-plant
                        uda_id       = ls_mat_details-uda_id
                        uda_value_id = ls_mat_details-uda_value_id
                        uda_id_text  = ls_mat_details-uda_id_text
                        status       = |Genric { ls_mat_details-material } does not Exist| )
               TO lt_uda_logs.
        CONTINUE.
      ENDIF.

      " Validate Variant Material Exist in system.
      IF         ls_mat_details-material_var IS NOT INITIAL
         AND NOT line_exists( lt_variant_mat[ product = ls_mat_details-material_var ] ).
        APPEND VALUE #( material     = ls_mat_details-material
                        material_var = ls_mat_details-material_var
                        sales_org    = ls_mat_details-sales_org
                        dist_channel = ls_mat_details-dist_channel
                        plant        = ls_mat_details-plant
                        uda_id       = ls_mat_details-uda_id
                        uda_value_id = ls_mat_details-uda_value_id
                        uda_id_text  = ls_mat_details-uda_id_text
                        status       = |Genric Material { ls_mat_details-material_var } does not Exist| )
               TO lt_uda_logs.
        CONTINUE.
      ENDIF.

      " Validate UDA ID and Value ID.
      IF         ls_mat_details-uda_id IS NOT INITIAL
         AND NOT line_exists( lt_uda_ids[ udaid = ls_mat_details-uda_id ] ).
        APPEND VALUE #( material     = ls_mat_details-material
                        material_var = ls_mat_details-material_var
                        sales_org    = ls_mat_details-sales_org
                        dist_channel = ls_mat_details-dist_channel
                        plant        = ls_mat_details-plant
                        uda_id       = ls_mat_details-uda_id
                        uda_value_id = ls_mat_details-uda_value_id
                        uda_id_text  = ls_mat_details-uda_id_text
                        status       = |UDA ID { ls_mat_details-uda_id } does not Exist| )
               TO lt_uda_logs.
        CONTINUE.
      ENDIF.

      IF         ls_mat_details-uda_value_id IS NOT INITIAL
         AND NOT line_exists( lt_uda_ids[ udaid   = ls_mat_details-uda_id
                                          valudid = ls_mat_details-uda_value_id ] ).
        APPEND VALUE #( material     = ls_mat_details-material
                        material_var = ls_mat_details-material_var
                        sales_org    = ls_mat_details-sales_org
                        dist_channel = ls_mat_details-dist_channel
                        plant        = ls_mat_details-plant
                        uda_id       = ls_mat_details-uda_id
                        uda_value_id = ls_mat_details-uda_value_id
                        uda_id_text  = ls_mat_details-uda_id_text
                        status       = |Value ID { ls_mat_details-uda_value_id } and | &&
                                       |UDA ID { ls_mat_details-uda_id } combination does not Exist | )
               TO lt_uda_logs.
        CONTINUE.
      ENDIF.

      IF NOT line_exists( lt_paramter[ actioncode = 'VALIDATION_SALES_ORG' ] ).
        DATA(lv_no_sales_org) = abap_true.
      ENDIF.

      " If both Material and Variant Material is passed.
      IF ls_mat_details-material IS NOT INITIAL AND ls_mat_details-material_var IS NOT INITIAL.

        " Validate same combination of UDA ID exist
        IF line_exists( lt_mat_assign[ matnr   = |{ ls_mat_details-material ALPHA = OUT }|
                                       zvarmat = |{ ls_mat_details-material_var ALPHA = OUT }|
                                       werks   = ls_mat_details-plant
                                       zudaid  = ls_mat_details-uda_id ] ).
          APPEND VALUE #( material     = ls_mat_details-material
                          material_var = ls_mat_details-material_var
                          sales_org    = ls_mat_details-sales_org
                          dist_channel = ls_mat_details-dist_channel
                          plant        = ls_mat_details-plant
                          uda_id       = ls_mat_details-uda_id
                          uda_value_id = ls_mat_details-uda_value_id
                          uda_id_text  = ls_mat_details-uda_id_text
                          status       = |Duplicate recrod with same UDA ID { ls_mat_details-uda_id }| )
                 TO lt_uda_logs.
          CLEAR ls_mat_details.
          EXIT.
        ENDIF.

      ENDIF.

      " Validate Plant
      IF ls_mat_details-plant IS NOT INITIAL.

        DATA(ls_plant_details) = VALUE #( lt_plant_details[ plant = ls_mat_details-plant ] OPTIONAL ).
        IF ls_plant_details IS INITIAL.
          APPEND VALUE #( material     = ls_mat_details-material
                          material_var = ls_mat_details-material_var
                          sales_org    = ls_mat_details-sales_org
                          dist_channel = ls_mat_details-dist_channel
                          plant        = ls_mat_details-plant
                          uda_id       = ls_mat_details-uda_id
                          uda_value_id = ls_mat_details-uda_value_id
                          uda_id_text  = ls_mat_details-uda_id_text
                          status       = |Invalid Plant { ls_mat_details-plant }| )
                 TO lt_uda_logs.
          CLEAR: ls_mat_details,
                 ls_mat_details.
          CONTINUE.
        ENDIF.
      ENDIF.

      " Extend the Product for all variant product
      IF ls_mat_details-material_var IS INITIAL AND ls_material-productcategory = 01.
        LOOP AT lt_genric_variant_mat INTO DATA(ls_genric_variant_mat)
             WHERE crossplantconfigurableproduct = ls_mat_details-material.

          " Validate same combination of UDA ID exist
          IF line_exists( lt_mat_assign[ matnr   = ls_mat_details-material
                                         zvarmat = ls_genric_variant_mat-product
                                         werks   = ls_mat_details-plant
                                         zudaid  = ls_mat_details-uda_id ] ).
            APPEND VALUE #( material     = ls_mat_details-material
                            material_var = ls_mat_details-material_var
                            sales_org    = ls_mat_details-sales_org
                            dist_channel = ls_mat_details-dist_channel
                            plant        = ls_mat_details-plant
                            uda_id       = ls_mat_details-uda_id
                            uda_value_id = ls_mat_details-uda_value_id
                            uda_id_text  = ls_mat_details-uda_id_text
                            status       = |Duplicate recrod with same UDA ID { ls_mat_details-uda_id }| )
                   TO lt_uda_logs.
            CLEAR ls_mat_details.
            EXIT.
          ENDIF.

          " If user provides plant in upload file, do not look for Sales organization and distribution channel
          " from parameter table. Check the data from T001W and fill the relevant details.
          IF ls_plant_details IS NOT INITIAL.
            DATA(ls_mat_assign_db) = VALUE #( lt_mat_assign_db[ material        = ls_mat_details-material
                                                                materialvariant = ls_genric_variant_mat-product
                                                                plant           = ls_mat_details-plant
                                                                udaid           = ls_mat_details-uda_id ] OPTIONAL ).

            ls_mat_assign = VALUE #( matnr           = ls_mat_details-material
                                     zvarmat         = ls_genric_variant_mat-product
                                     vkorg           = ls_plant_details-salesorganization
                                     vtweg           = ls_plant_details-distributionchannel
                                     werks           = ls_mat_details-plant
                                     zudaid          = ls_mat_details-uda_id
                                     zuda_valueid    = ls_mat_details-uda_value_id
                                     zuda_id_text    = ls_mat_details-uda_id_text
                                     created_by      = COND #( WHEN ls_mat_assign_db-createdby IS NOT INITIAL
                                                               THEN ls_mat_assign_db-createdby
                                                               ELSE sy-uname )
                                     created_at      = COND #( WHEN ls_mat_assign_db-createdat IS NOT INITIAL
                                                               THEN ls_mat_assign_db-createdat
                                                               ELSE lv_utc_tstmp )
                                     last_changed_by = COND #( WHEN ls_mat_assign_db IS NOT INITIAL
                                                               THEN sy-uname
                                                               ELSE space )
                                     last_changed_at = COND #( WHEN ls_mat_assign_db IS NOT INITIAL
                                                               THEN lv_utc_tstmp
                                                               ELSE space ) ).
            APPEND ls_mat_assign TO lt_mat_assign.

            " Extend the Material to UDA Automation if it is Active.
            prepare_uda_mat_automation( EXPORTING is_mat_assign     = ls_mat_assign
                                                  it_parameters     = lt_paramter
                                                  iv_classification = lv_classification
                                        CHANGING  ct_mat_assign     = lt_mat_assign ).

            CLEAR: ls_genric_variant_mat,
                   ls_mat_assign_db,
                   ls_mat_assign.
            CONTINUE.
          ENDIF.

          " If user maintained Sales Organization and distribution channel in parameter table,
          " then extend the material to all the combinations.
          IF lv_no_sales_org = abap_false.

            " Extend the Product for all sales organization maintained in parameter table
            LOOP AT lt_paramter INTO DATA(ls_para_sales_org) WHERE     actioncode   = 'VALIDATION_SALES_ORG'
                                                                   AND propertyval2 = lv_classification.
              " Extend the Product for all distribution channel maintained in parameter table
              LOOP AT lt_paramter INTO DATA(ls_para_dist_chnl) WHERE     actioncode   = 'VALIDATION_DISTRIBUTION_CHNL'
                                                                     AND propertyval2 = lv_classification.
                ls_mat_assign_db = VALUE #( lt_mat_assign_db[ material         = ls_mat_details-material
                                                              materialvariant  = ls_genric_variant_mat-product
                                                              salesorg         = ls_para_sales_org-propertyval1
                                                              distributionchnl = ls_para_dist_chnl-propertyval1
                                                              plant            = ls_mat_details-plant
                                                              udaid            = ls_mat_details-uda_id ] OPTIONAL ).

                ls_mat_assign = VALUE #( matnr           = ls_mat_details-material
                                         zvarmat         = ls_genric_variant_mat-product
                                         vkorg           = ls_para_sales_org-propertyval1
                                         vtweg           = ls_para_dist_chnl-propertyval1
                                         werks           = ls_mat_details-plant
                                         zudaid          = ls_mat_details-uda_id
                                         zuda_valueid    = ls_mat_details-uda_value_id
                                         zuda_id_text    = ls_mat_details-uda_id_text
                                         created_by      = COND #( WHEN ls_mat_assign_db-createdby IS NOT INITIAL
                                                                   THEN ls_mat_assign_db-createdby
                                                                   ELSE sy-uname )
                                         created_at      = COND #( WHEN ls_mat_assign_db-createdat IS NOT INITIAL
                                                                   THEN ls_mat_assign_db-createdat
                                                                   ELSE lv_utc_tstmp )
                                         last_changed_by = COND #( WHEN ls_mat_assign_db IS NOT INITIAL
                                                                   THEN sy-uname
                                                                   ELSE space )
                                         last_changed_at = COND #( WHEN ls_mat_assign_db IS NOT INITIAL
                                                                   THEN lv_utc_tstmp
                                                                   ELSE space ) ).
                APPEND ls_mat_assign TO lt_mat_assign.

                " Extend the Material to UDA Automation if it is Active.
                prepare_uda_mat_automation( EXPORTING is_mat_assign     = ls_mat_assign
                                                      it_parameters     = lt_paramter
                                                      iv_classification = lv_classification
                                            CHANGING  ct_mat_assign     = lt_mat_assign ).
                CLEAR: ls_para_dist_chnl,
                       ls_mat_assign_db,
                       ls_mat_assign.
              ENDLOOP.
              CLEAR ls_para_sales_org.
            ENDLOOP.

            CLEAR: ls_genric_variant_mat,
                   ls_mat_assign_db.
            CONTINUE.
          ENDIF.

          " No Sales org. maintained in parameter table, assign the material to UDA without sales org.
          ls_mat_assign_db = VALUE #( lt_mat_assign_db[ material        = ls_mat_details-material
                                                        materialvariant = ls_genric_variant_mat-product
                                                        plant           = ls_mat_details-plant
                                                        udaid           = ls_mat_details-uda_id ] OPTIONAL ).

          ls_mat_assign = VALUE #( matnr           = ls_mat_details-material
                                   zvarmat         = ls_genric_variant_mat-product
                                   werks           = ls_mat_details-plant
                                   zudaid          = ls_mat_details-uda_id
                                   zuda_valueid    = ls_mat_details-uda_value_id
                                   zuda_id_text    = ls_mat_details-uda_id_text
                                   created_by      = COND #( WHEN ls_mat_assign_db-createdby IS NOT INITIAL
                                                             THEN ls_mat_assign_db-createdby
                                                             ELSE sy-uname )
                                   created_at      = COND #( WHEN ls_mat_assign_db-createdat IS NOT INITIAL
                                                             THEN ls_mat_assign_db-createdat
                                                             ELSE lv_utc_tstmp )
                                   last_changed_by = COND #( WHEN ls_mat_assign_db IS NOT INITIAL
                                                             THEN sy-uname
                                                             ELSE space )
                                   last_changed_at = COND #( WHEN ls_mat_assign_db IS NOT INITIAL
                                                             THEN lv_utc_tstmp
                                                             ELSE space ) ).
          APPEND ls_mat_assign TO lt_mat_assign.

          " Extend the Material to UDA Automation if it is Active.
          prepare_uda_mat_automation( EXPORTING is_mat_assign     = ls_mat_assign
                                                it_parameters     = lt_paramter
                                                iv_classification = lv_classification
                                      CHANGING  ct_mat_assign     = lt_mat_assign ).
          CLEAR: ls_genric_variant_mat,
                 ls_mat_assign_db,
                 ls_mat_assign.
        ENDLOOP.

      ELSE.

        " Variant Material.
        IF ls_material-productcategory = 02 AND ls_mat_details-material IS INITIAL.
          ls_mat_details-material = VALUE #( lt_genric_variant_mat[
                                                 product = ls_mat_details-material_var ]-crossplantconfigurableproduct OPTIONAL ).
        ENDIF.

        " Validate same combination of UDA ID exist
        IF line_exists( lt_mat_assign[ matnr   = ls_mat_details-material
                                       zvarmat = ls_mat_details-material_var
                                       werks   = ls_mat_details-plant
                                       zudaid  = ls_mat_details-uda_id ] ).
          APPEND VALUE #( material     = ls_mat_details-material
                          material_var = ls_mat_details-material_var
                          sales_org    = ls_mat_details-sales_org
                          dist_channel = ls_mat_details-dist_channel
                          plant        = ls_mat_details-plant
                          uda_id       = ls_mat_details-uda_id
                          uda_value_id = ls_mat_details-uda_value_id
                          uda_id_text  = ls_mat_details-uda_id_text
                          status       = |Duplicate recrod with same UDA ID { ls_mat_details-uda_id }| )
                 TO lt_uda_logs.
          CLEAR ls_mat_details.
          CONTINUE.
        ENDIF.

        " If user provides plant in upload file, do not look for Sales organization and distribution channel
        " from parameter table. Check the data from T001W and fill the relevant details.
        IF ls_plant_details IS NOT INITIAL.
          ls_mat_assign_db = VALUE #( lt_mat_assign_db[ material        = ls_mat_details-material
                                                        materialvariant = ls_mat_details-material_var
                                                        plant           = ls_mat_details-plant
                                                        udaid           = ls_mat_details-uda_id ] OPTIONAL ).

          ls_mat_assign = VALUE #( matnr           = ls_mat_details-material
                                   zvarmat         = ls_mat_details-material_var
                                   vkorg           = ls_plant_details-salesorganization
                                   vtweg           = ls_plant_details-distributionchannel
                                   werks           = ls_mat_details-plant
                                   zudaid          = ls_mat_details-uda_id
                                   zuda_valueid    = ls_mat_details-uda_value_id
                                   zuda_id_text    = ls_mat_details-uda_id_text
                                   created_by      = COND #( WHEN ls_mat_assign_db-createdby IS NOT INITIAL
                                                             THEN ls_mat_assign_db-createdby
                                                             ELSE sy-uname )
                                   created_at      = COND #( WHEN ls_mat_assign_db-createdat IS NOT INITIAL
                                                             THEN ls_mat_assign_db-createdat
                                                             ELSE lv_utc_tstmp )
                                   last_changed_by = COND #( WHEN ls_mat_assign_db IS NOT INITIAL
                                                             THEN sy-uname
                                                             ELSE space )
                                   last_changed_at = COND #( WHEN ls_mat_assign_db IS NOT INITIAL
                                                             THEN lv_utc_tstmp
                                                             ELSE space ) ).
          APPEND ls_mat_assign TO lt_mat_assign.

          " Extend the Material to UDA Automation if it is Active.
          prepare_uda_mat_automation( EXPORTING is_mat_assign     = ls_mat_assign
                                                it_parameters     = lt_paramter
                                                iv_classification = lv_classification
                                      CHANGING  ct_mat_assign     = lt_mat_assign ).
          CLEAR: ls_mat_details,
                 ls_mat_assign_db,
                 ls_mat_assign.
          CONTINUE.
        ENDIF.

        " Extend the Product for all sales organization maintained in parameter table
        IF lv_no_sales_org = abap_false.
          LOOP AT lt_paramter INTO ls_para_sales_org WHERE     actioncode   = 'VALIDATION_SALES_ORG'
                                                           AND propertyval2 = lv_classification.
            " Extend the Product for all distribution channel maintained in parameter table
            LOOP AT lt_paramter INTO ls_para_dist_chnl WHERE     actioncode   = 'VALIDATION_DISTRIBUTION_CHNL'
                                                             AND propertyval2 = lv_classification.

              ls_mat_assign_db = VALUE #( lt_mat_assign_db[ material         = ls_mat_details-material
                                                            materialvariant  = ls_mat_details-material_var
                                                            salesorg         = ls_para_sales_org-propertyval1
                                                            distributionchnl = ls_para_dist_chnl-propertyval1
                                                            plant            = ls_mat_details-plant
                                                            udaid            = ls_mat_details-uda_id ] OPTIONAL ).

              ls_mat_assign = VALUE #( matnr           = ls_mat_details-material
                                       zvarmat         = ls_mat_details-material_var
                                       vkorg           = ls_para_sales_org-propertyval1
                                       vtweg           = ls_para_dist_chnl-propertyval1
                                       werks           = ls_mat_details-plant
                                       zudaid          = ls_mat_details-uda_id
                                       zuda_valueid    = ls_mat_details-uda_value_id
                                       zuda_id_text    = ls_mat_details-uda_id_text
                                       created_by      = COND #( WHEN ls_mat_assign_db-createdby IS NOT INITIAL
                                                                 THEN ls_mat_assign_db-createdby
                                                                 ELSE sy-uname )
                                       created_at      = COND #( WHEN ls_mat_assign_db-createdat IS NOT INITIAL
                                                                 THEN ls_mat_assign_db-createdat
                                                                 ELSE lv_utc_tstmp )
                                       last_changed_by = COND #( WHEN ls_mat_assign_db IS NOT INITIAL
                                                                 THEN sy-uname
                                                                 ELSE space )
                                       last_changed_at = COND #( WHEN ls_mat_assign_db IS NOT INITIAL
                                                                 THEN lv_utc_tstmp
                                                                 ELSE space ) ).
              APPEND ls_mat_assign TO lt_mat_assign.

              " Extend the Material to UDA Automation if it is Active.
              prepare_uda_mat_automation( EXPORTING is_mat_assign     = ls_mat_assign
                                                    it_parameters     = lt_paramter
                                                    iv_classification = lv_classification
                                          CHANGING  ct_mat_assign     = lt_mat_assign ).
              CLEAR: ls_para_dist_chnl,
                     ls_mat_assign_db,
                     ls_mat_assign.
            ENDLOOP.

            CLEAR ls_para_sales_org.
          ENDLOOP.

          CLEAR ls_mat_details.
          CONTINUE.
        ENDIF.

        " No Sales organization maintained in parameter table, assign the material to UDA without sales org.
        ls_mat_assign_db = VALUE #( lt_mat_assign_db[ material        = ls_mat_details-material
                                                      materialvariant = ls_mat_details-material_var
                                                      plant           = ls_mat_details-plant
                                                      udaid           = ls_mat_details-uda_id ] OPTIONAL ).
        ls_mat_assign = VALUE #( matnr           = ls_mat_details-material
                                 zvarmat         = ls_mat_details-material_var
                                 werks           = ls_mat_details-plant
                                 zudaid          = ls_mat_details-uda_id
                                 zuda_valueid    = ls_mat_details-uda_value_id
                                 zuda_id_text    = ls_mat_details-uda_id_text
                                 created_by      = COND #( WHEN ls_mat_assign_db-createdby IS NOT INITIAL
                                                           THEN ls_mat_assign_db-createdby
                                                           ELSE sy-uname )
                                 created_at      = COND #( WHEN ls_mat_assign_db-createdat IS NOT INITIAL
                                                           THEN ls_mat_assign_db-createdat
                                                           ELSE lv_utc_tstmp )
                                 last_changed_by = COND #( WHEN ls_mat_assign_db IS NOT INITIAL
                                                           THEN sy-uname
                                                           ELSE space )
                                 last_changed_at = COND #( WHEN ls_mat_assign_db IS NOT INITIAL
                                                           THEN lv_utc_tstmp
                                                           ELSE space ) ).
        APPEND ls_mat_assign TO lt_mat_assign.

        " Extend the Material to UDA Automation if it is Active.
        prepare_uda_mat_automation( EXPORTING is_mat_assign     = ls_mat_assign
                                              it_parameters     = lt_paramter
                                              iv_classification = lv_classification
                                    CHANGING  ct_mat_assign     = lt_mat_assign ).
      ENDIF.

      CLEAR: ls_mat_details,
             ls_mat_assign_db,
             ls_mat_assign.
    ENDLOOP.

    " Convert logs into base64
    IF lt_uda_logs IS NOT INITIAL.
      ev_log_base64 = prepare_base64_mat_asgn( lt_uda_logs ).
      RETURN.
    ENDIF.

    " UDA Table Update
    DATA(lo_uda_excel_inst) = zcl_mda_uda_excel_util=>get_instance( ).
    ev_uda_table_upd_status = lo_uda_excel_inst->mat_assign_table_update( it_mat_assign_id = lt_mat_assign  ).
  ENDMETHOD.

  METHOD zif_mda_uda_data_upld_util~delete_uda.
    TYPES: BEGIN OF lty_index_map,
             index      TYPE i,
             abap_field TYPE string,
           END OF lty_index_map.
    TYPES lt_index_map TYPE STANDARD TABLE OF lty_index_map WITH EMPTY KEY.

    DATA lt_uda_id_delete  TYPE zif_mda_uda_data_upld_util=>gt_uda_id_upload.
    DATA lt_mat_asn_delete TYPE zif_mda_uda_data_upld_util=>gt_uda_assignment_delete.
    DATA lt_index_map      TYPE lt_index_map.

    DATA lv_matnr          TYPE c LENGTH 18.
    DATA lv_uda_id         TYPE n LENGTH 6.

    DATA lo_data           TYPE REF TO data.
    FIELD-SYMBOLS <lt_worksheet> TYPE INDEX TABLE.
    FIELD-SYMBOLS <fs_cell>      TYPE any.
    FIELD-SYMBOLS <fs_target>    TYPE any.

    IF ls_upload_details-content IS NOT INITIAL.
      DATA(lo_excel_util) = zcl_mda_uda_excel_util=>get_instance( ).
      lo_excel_util->decode_base64_xstring( EXPORTING iv_base64   = ls_upload_details-content
                                            CHANGING  co_xcel_ref = lo_data ).

      ASSIGN lo_data->* TO <lt_worksheet>.
    ENDIF.

    IF ls_upload_details-udacreate = abap_true.
      IF ls_upload_details-content IS NOT INITIAL.
        " UDA Structure
        lt_index_map = VALUE #( ( index      = 1 abap_field = 'UDAID' )
                                ( index      = 2 abap_field = 'UDAID_TEXT' )
                                ( index      = 3 abap_field = 'UDA_VALUEID' )
                                ( index      = 4 abap_field = 'UDA_VALUEID_TEXT' )
                                ( index      = 5 abap_field = 'UDA_TYPE' ) ).

        " Process data rows
        LOOP AT <lt_worksheet> FROM 2 ASSIGNING FIELD-SYMBOL(<fs_row>).
          APPEND INITIAL LINE TO lt_uda_id_delete ASSIGNING FIELD-SYMBOL(<fs_struct>).
          LOOP AT lt_index_map INTO DATA(ls_index_map).
            ASSIGN COMPONENT ls_index_map-index OF STRUCTURE <fs_row> TO <fs_cell>.
            IF sy-subrc <> 0.
              CONTINUE.
            ENDIF.

            ASSIGN COMPONENT ls_index_map-abap_field OF STRUCTURE <fs_struct> TO <fs_target>.
            IF sy-subrc <> 0.
              CONTINUE.
            ENDIF.

            IF ls_index_map-abap_field = 'UDAID' OR ls_index_map-abap_field = 'UDA_VALUEID'.
              lv_uda_id = <fs_cell>.
              lv_uda_id = |{ lv_uda_id ALPHA = IN }|.
              <fs_cell> = lv_uda_id.
            ENDIF.
            <fs_target> = <fs_cell>.
          ENDLOOP.
        ENDLOOP.
      ENDIF.

      IF     lt_uda_id_delete            IS INITIAL AND ls_upload_details-udaid IS INITIAL
         AND ls_upload_details-udaidhigh IS INITIAL.
        ev_no_data_exist = 'No data in upload file'.
        RETURN.
      ENDIF.

      " Delete the UI and Value ID. Capture logs if any master data issue
      delete_uda_details( EXPORTING it_uda_id               = lt_uda_id_delete
                                    is_uda_details          = ls_upload_details
                          IMPORTING ev_log_base64           = ev_log_base64
                                    ev_uda_table_upd_status = ev_uda_table_upd_status
                                    ev_no_data_exist        = ev_no_data_exist ).

    ELSE.

      IF ls_upload_details-content IS NOT INITIAL.
        " Material Structure
        lt_index_map = VALUE #( ( index      = 1 abap_field = 'MATERIAL' )
                                ( index      = 2 abap_field = 'MATERIAL_VAR' )
                                ( index      = 3 abap_field = 'PLANT' )
                                ( index      = 4 abap_field = 'UDA_ID' )
                                ( index      = 5 abap_field = 'UDA_VALUE_ID' )
                                ( index      = 6 abap_field = 'UDA_ID_TEXT' ) ).

        " Process data rows
        LOOP AT <lt_worksheet> FROM 2 ASSIGNING <fs_row>.
          APPEND INITIAL LINE TO lt_mat_asn_delete ASSIGNING FIELD-SYMBOL(<fs_struct_mat>).
          LOOP AT lt_index_map INTO ls_index_map.
            ASSIGN COMPONENT ls_index_map-index OF STRUCTURE <fs_row> TO <fs_cell>.
            IF sy-subrc <> 0.
              CONTINUE.
            ENDIF.

            ASSIGN COMPONENT ls_index_map-abap_field OF STRUCTURE <fs_struct_mat> TO <fs_target>.
            IF sy-subrc <> 0.
              CONTINUE.
            ENDIF.

            IF ls_index_map-abap_field = 'MATERIAL' OR ls_index_map-abap_field = 'MATERIAL_VAR'.
              lv_matnr  = <fs_cell>.
              lv_matnr  = |{ lv_matnr ALPHA = IN } |.
              <fs_cell> = lv_matnr.
            ELSEIF ls_index_map-abap_field = 'UDA_ID' OR ls_index_map-abap_field = 'UDA_VALUE_ID'.
              lv_uda_id = <fs_cell>.
              lv_uda_id = |{ lv_uda_id ALPHA = IN }|.
              <fs_cell> = lv_uda_id.
            ENDIF.
            <fs_target> = <fs_cell>.
          ENDLOOP.
        ENDLOOP.

        IF     lt_mat_asn_delete              IS INITIAL AND ls_upload_details-material IS INITIAL
           AND ls_upload_details-materialhigh IS INITIAL.
          ev_no_data_exist = 'No data in upload file'.
          RETURN.
        ENDIF.
      ENDIF.

      " Delete Material Assignment
      delete_mat_assign( EXPORTING it_mat_details          = lt_mat_asn_delete
                                   is_uda_details          = ls_upload_details
                         IMPORTING ev_log_base64           = ev_log_base64
                                   ev_uda_table_upd_status = ev_uda_table_upd_status
                                   ev_no_data_exist        = ev_no_data_exist ).
    ENDIF.
  ENDMETHOD.

  METHOD prepare_base64_udaid.
    DATA lv_excel_str TYPE string.
    DATA lv_header    TYPE string.
    DATA lv_line      TYPE string.
    DATA lv_cr        TYPE c LENGTH 4 VALUE '0x0D'. " Carriage Return
    DATA lv_lf        TYPE c LENGTH 4 VALUE '0x0A'. " Line Feed

    " Add header
    lv_header = 'UDA ID,UDA ID Description,UDA Value ID,UDA Value Description,UDA Type, Status'.
    CONCATENATE lv_header cl_abap_char_utilities=>newline INTO lv_excel_str.

    " Add UDA ID Lines
    LOOP AT it_uda_logs INTO DATA(ls_upd_logs).

        " Remove carriage return
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf IN ls_upd_logs-udaid_text WITH ''.
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf IN ls_upd_logs-uda_valueid_text WITH ''.

        " Remove line feed
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN ls_upd_logs-udaid_text WITH ''.
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN ls_upd_logs-uda_valueid_text WITH ''.

        " Remove tab characters
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>horizontal_tab IN ls_upd_logs-udaid_text WITH ''.
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>horizontal_tab IN ls_upd_logs-uda_valueid_text WITH ''.

        " Optional: remove any remaining non-printable characters
        REPLACE ALL OCCURRENCES OF REGEX '[^\x20-\x7E]' IN ls_upd_logs-udaid_text WITH ''.
        REPLACE ALL OCCURRENCES OF REGEX '[^\x20-\x7E]' IN ls_upd_logs-uda_valueid_text WITH ''.

      CONCATENATE ls_upd_logs-udaid ls_upd_logs-udaid_text ls_upd_logs-uda_valueid
                  ls_upd_logs-uda_valueid_text ls_upd_logs-uda_type ls_upd_logs-status
                  INTO lv_line SEPARATED BY ','.
      CONCATENATE lv_excel_str lv_line cl_abap_char_utilities=>newline INTO lv_excel_str.
      CLEAR: lv_line,
             ls_upd_logs.
    ENDLOOP.

    IF lv_excel_str IS NOT INITIAL.
      DATA(lo_instance) = zcl_mda_uda_excel_util=>get_instance( ).
      rv_base64 = lo_instance->convert_base64( iv_input = lv_excel_str ).
    ENDIF.
  ENDMETHOD.

  METHOD prepare_base64_mat_asgn.
    DATA lv_excel_str TYPE string.
    DATA lv_header    TYPE string.


    " Add header
    lv_header = |Generic Material,Variant Material,Sales Organization,Distribution Channel,| &&
                |Plant,UDA ID,UDA Value ID,UDA Free Text,Status|.
    CONCATENATE lv_header cl_abap_char_utilities=>newline INTO lv_excel_str.


    " Add UDA ID Lines
    LOOP AT it_uda_logs INTO DATA(ls_upd_logs).
      CONCATENATE ls_upd_logs-material ls_upd_logs-material_var ls_upd_logs-sales_org
                  ls_upd_logs-dist_channel ls_upd_logs-plant ls_upd_logs-uda_id
                  ls_upd_logs-uda_value_id ls_upd_logs-uda_id_text ls_upd_logs-status
                  INTO DATA(lv_line) SEPARATED BY ','.
      CONCATENATE lv_excel_str lv_line cl_abap_char_utilities=>newline INTO lv_excel_str.
      CLEAR: lv_line,
             ls_upd_logs.
    ENDLOOP.

    IF lv_excel_str IS NOT INITIAL.
      DATA(lo_instance) = zcl_mda_uda_excel_util=>get_instance( ).
      rv_base64 = lo_instance->convert_base64( iv_input = lv_excel_str ).
    ENDIF.
  ENDMETHOD.

  METHOD delete_mat_assign.
    DATA lt_uda_logs    TYPE gt_mat_asgn_del_logs.
    DATA lt_mat_assign  TYPE zmda_uda_mat_asign_t.
    DATA lr_matnr       TYPE RANGE OF matnr.
    DATA lv_matnr       TYPE c LENGTH 18.
    DATA lv_matnr_high  TYPE c LENGTH 18.
    DATA lv_matnr1      TYPE c LENGTH 18.
    DATA lv_matnr_high1 TYPE c LENGTH 18.
    DATA lv_where       TYPE string.

    IF it_mat_details IS NOT INITIAL.

      " Classification
      DATA(lv_classification) = to_upper( is_uda_details-classification ).

      " SAP Out Format conversion.
      DATA(lt_mat_details) = it_mat_details.
      LOOP AT lt_mat_details ASSIGNING FIELD-SYMBOL(<lfs_mat_details>).
        <lfs_mat_details>-material     = <lfs_mat_details>-material.
        <lfs_mat_details>-material_var = <lfs_mat_details>-material_var.
      ENDLOOP.

      " Fetch the Material details from UDA Mat assignment table based on generic material.
      DATA(lt_mat_details_genric) = lt_mat_details.
      DELETE lt_mat_details_genric WHERE material IS INITIAL.
      IF lt_mat_details_genric IS NOT INITIAL.
        SELECT * FROM z_i_mda_mat_uda_assignment
          FOR ALL ENTRIES IN @lt_mat_details_genric
          WHERE material          = @lt_mat_details_genric-material
            AND udaclassification = @lv_classification
          INTO TABLE @DATA(lt_mat_assign_db).
      ENDIF.

      " Fetch the Material details from UDA Mat assignment table based on variant material.
      DATA(lt_mat_details_variant) = lt_mat_details.
      DELETE lt_mat_details_variant WHERE material_var IS INITIAL.
      IF lt_mat_details_variant IS NOT INITIAL.
        SELECT * FROM z_i_mda_mat_uda_assignment
          FOR ALL ENTRIES IN @lt_mat_details_variant
          WHERE materialvariant   = @lt_mat_details_variant-material_var
            AND udaclassification = @lv_classification
          APPENDING TABLE @lt_mat_assign_db.
      ENDIF.

      " Fetch the Material details based on value ID.
      DATA(lt_mat_details_uda_id) = lt_mat_details.
      DELETE lt_mat_details_uda_id WHERE uda_id IS INITIAL.
      IF lt_mat_details_uda_id IS NOT INITIAL.
        SELECT * FROM z_i_mda_mat_uda_assignment
          FOR ALL ENTRIES IN @lt_mat_details_uda_id
          WHERE udaid             = @lt_mat_details_uda_id-uda_id
            AND udaclassification = @lv_classification
          APPENDING TABLE @lt_mat_assign_db.
      ENDIF.

      LOOP AT it_mat_details INTO DATA(ls_mat_details).

        lv_matnr      = ls_mat_details-material.
        lv_matnr_high = ls_mat_details-material_var.

        " First check the deletion with Generic Material, Variant Material and UDA ID combination exist.
        IF     ls_mat_details-material IS NOT INITIAL AND ls_mat_details-material_var IS NOT INITIAL
           AND ls_mat_details-uda_id   IS NOT INITIAL.
          IF line_exists( lt_mat_assign_db[ material        = lv_matnr
                                            materialvariant = lv_matnr_high
                                            udaid           = ls_mat_details-uda_id  ] ).
            " Prepare where clause.
            DATA(lv_data_exist) = abap_true.
            lv_where = |MATERIAL = '{ lv_matnr }' AND MATERIALVARIANT = '{ lv_matnr_high }' | &&
                       |AND UDAID = { ls_mat_details-uda_id }|.
          ELSE.
            " Update error log.
            APPEND VALUE #( material     = ls_mat_details-material
                            material_var = ls_mat_details-material_var
                            plant        = ls_mat_details-plant
                            uda_id       = ls_mat_details-uda_id
                            uda_value_id = ls_mat_details-uda_value_id
                            uda_id_text  = ls_mat_details-uda_id_text
                            status       = |Material { ls_mat_details-material } | &&
                                           |Variant { ls_mat_details-material_var } | &&
                                           |UDA ID { ls_mat_details-uda_id } does not Exist| )
                   TO lt_uda_logs.
          ENDIF.

        ELSEIF ls_mat_details-material IS NOT INITIAL AND ls_mat_details-material_var IS NOT INITIAL.

          LOOP AT it_mat_details TRANSPORTING NO FIELDS WHERE     material      = ls_mat_details-material
                                                              AND material_var  = ls_mat_details-material_var
                                                              AND uda_id       IS NOT INITIAL.
            DATA(lv_higher_level_data_exist) = abap_true.
            EXIT.
          ENDLOOP.

          IF line_exists( lt_mat_assign_db[ material        = lv_matnr
                                            materialvariant = lv_matnr_high ] ).
            lv_data_exist = abap_true.
            lv_where = |MATERIAL = '{ lv_matnr }' AND MATERIALVARIANT = '{ lv_matnr_high }'|.

          ELSE.
            " Update error log.
            APPEND VALUE #( material     = ls_mat_details-material
                            material_var = ls_mat_details-material_var
                            plant        = ls_mat_details-plant
                            uda_id       = ls_mat_details-uda_id
                            uda_value_id = ls_mat_details-uda_value_id
                            uda_id_text  = ls_mat_details-uda_id_text
                            status       = |Material { ls_mat_details-material } | &&
                                           |Variant { ls_mat_details-material_var } does not Exist| )
                   TO lt_uda_logs.
          ENDIF.
        ELSEIF ls_mat_details-material IS NOT INITIAL.

          LOOP AT it_mat_details TRANSPORTING NO FIELDS WHERE     material = ls_mat_details-material
                                                              AND (    material_var IS NOT INITIAL
                                                                    OR uda_id       IS NOT INITIAL ).
            lv_higher_level_data_exist = abap_true.
          ENDLOOP.

          IF line_exists( lt_mat_assign_db[ material = lv_matnr ] ).
            lv_data_exist = abap_true.
            lv_where = |MATERIAL = '{ lv_matnr }'|.
          ELSE.
            " Update error log.
            APPEND VALUE #( material     = ls_mat_details-material
                            material_var = ls_mat_details-material_var
                            plant        = ls_mat_details-plant
                            uda_id       = ls_mat_details-uda_id
                            uda_value_id = ls_mat_details-uda_value_id
                            uda_id_text  = ls_mat_details-uda_id_text
                            status       = |Material { ls_mat_details-material } does not Exist| )
                   TO lt_uda_logs.
          ENDIF.
        ENDIF.

        " Continue to next record if error exist.
        IF lv_data_exist = abap_false OR lv_higher_level_data_exist = abap_true.
          CLEAR: lv_data_exist,
                 lv_where,
                 ls_mat_details,
                 lv_higher_level_data_exist,
                 lv_matnr,
                 lv_matnr_high.
          CONTINUE.
        ENDIF.

        SELECT * FROM @lt_mat_assign_db AS matassign
          WHERE (lv_where)
          INTO TABLE @DATA(lt_uda_mat_assign).
        IF sy-subrc IS INITIAL.
          lt_mat_assign = VALUE #( BASE lt_mat_assign
                                   FOR ls_mat_assign IN lt_uda_mat_assign
                                   ( matnr                 = ls_mat_assign-material
                                     zvarmat               = ls_mat_assign-materialvariant
                                     vkorg                 = ls_mat_assign-salesorg
                                     vtweg                 = ls_mat_assign-distributionchnl
                                     werks                 = ls_mat_assign-plant
                                     zudaid                = ls_mat_assign-udaid
                                     zuda_valueid          = ls_mat_assign-valueid
                                     zuda_id_text          = ls_mat_assign-udaidtext
                                     created_by            = ls_mat_assign-createdby
                                     created_at            = ls_mat_assign-createdat
                                     last_changed_by       = ls_mat_assign-lastchangedby
                                     last_changed_at       = ls_mat_assign-lastchangedat
                                     local_last_changed_at = ls_mat_assign-locallastchangedat ) ).
        ENDIF.

        CLEAR: lv_data_exist,
               lv_where,
               ls_mat_details,
               lv_higher_level_data_exist,
               lv_matnr,
               lv_matnr_high.
      ENDLOOP.
    ELSE.

      lv_matnr      = |{ is_uda_details-material ALPHA = OUT }|.
      lv_matnr_high = |{ is_uda_details-materialhigh ALPHA = OUT }|.
      lv_matnr1 = |{ lv_matnr ALPHA = IN }|.
      lv_matnr_high1 = |{ lv_matnr_high ALPHA = IN }|.
      IF is_uda_details-material IS NOT INITIAL AND is_uda_details-materialhigh IS NOT INITIAL.
        APPEND VALUE #( sign   = 'I'
                        option = 'BT'
                        low    = lv_matnr
                        high   = lv_matnr_high ) TO lr_matnr.
        APPEND VALUE #( sign   = 'I'
                        option = 'BT'
                        low    = lv_matnr1
                        high   = lv_matnr_high1 ) TO lr_matnr.

      ELSEIF is_uda_details-material IS INITIAL AND is_uda_details-materialhigh IS NOT INITIAL.

        APPEND VALUE #( sign   = 'I'
                        option = 'BT'
                        low    = ''
                        high   = lv_matnr_high ) TO lr_matnr.
        APPEND VALUE #( sign   = 'I'
                        option = 'BT'
                        low    = ''
                        high   = lv_matnr_high1 ) TO lr_matnr.

      ELSEIF is_uda_details-material IS NOT INITIAL AND is_uda_details-materialhigh IS INITIAL.

        APPEND VALUE #( sign   = 'I'
                        option = 'EQ'
                        low    = lv_matnr ) TO lr_matnr.
        APPEND VALUE #( sign   = 'I'
                        option = 'EQ'
                        low    = lv_matnr1 ) TO lr_matnr.
      ENDIF.

      " Check at generic Material Level.
      lv_classification = to_upper( is_uda_details-classification ).
      SELECT z_i_mda_mat_uda_assignment~*
        FROM z_i_mda_mat_uda_assignment
               INNER JOIN
                 z_i_mda_uda_id ON  z_i_mda_mat_uda_assignment~udaid = z_i_mda_uda_id~udaid
                                AND z_i_mda_uda_id~udaclassification = @lv_classification
        WHERE material IN @lr_matnr
        INTO TABLE @lt_mat_assign_db.
      IF sy-subrc IS NOT INITIAL.
        " If not exist, check at Variant Level.
        SELECT z_i_mda_mat_uda_assignment~*
          FROM z_i_mda_mat_uda_assignment
                 INNER JOIN
                   z_i_mda_uda_id ON  z_i_mda_mat_uda_assignment~udaid = z_i_mda_uda_id~udaid
                                  AND z_i_mda_uda_id~udaclassification = @lv_classification
          WHERE materialvariant IN @lr_matnr
          INTO TABLE @lt_mat_assign_db.
      ENDIF.

      IF lt_mat_assign_db IS NOT INITIAL.

        " Fetch the sales organization and distribution channel for the Classification type.
        SELECT ricefid,
               actioncode,
               propseq,
               propname1,
               propertyval1,
               propname2,
               propertyval2
          FROM z_i_ca_parameter
          WHERE ricefid       = 'MDA-E-E0008'
            AND actioncode   IN ( 'VALIDATION_SALES_ORG' , 'VALIDATION_DISTRIBUTION_CHNL' )
            AND propname2     = 'ATI_OUNASS_ALL'
            AND propertyval2  = @lv_classification
          INTO TABLE @DATA(lt_parameter).

        LOOP AT lt_mat_assign_db INTO DATA(ls_mat_assign1).
          " Consider only valid Sales organization.
          IF NOT line_exists( lt_parameter[ actioncode   = 'VALIDATION_SALES_ORG'
                                            propertyval1 = ls_mat_assign1-salesorg  ] ).
            CONTINUE.
          ENDIF.

          " Consider only valid distribution channel.
          IF NOT line_exists( lt_parameter[ actioncode   = 'VALIDATION_DISTRIBUTION_CHNL'
                                            propertyval1 = ls_mat_assign1-distributionchnl  ] ).
            CONTINUE.
          ENDIF.

          APPEND VALUE #( matnr                 = ls_mat_assign1-material
                          zvarmat               = ls_mat_assign1-materialvariant
                          vkorg                 = ls_mat_assign1-salesorg
                          vtweg                 = ls_mat_assign1-distributionchnl
                          werks                 = ls_mat_assign1-plant
                          zudaid                = ls_mat_assign1-udaid
                          zuda_valueid          = ls_mat_assign1-valueid
                          zuda_id_text          = ls_mat_assign1-udaidtext
                          created_by            = ls_mat_assign1-createdby
                          created_at            = ls_mat_assign1-createdat
                          last_changed_by       = ls_mat_assign1-lastchangedby
                          last_changed_at       = ls_mat_assign1-lastchangedat
                          local_last_changed_at = ls_mat_assign1-locallastchangedat ) TO lt_mat_assign.
        ENDLOOP.

        IF lt_mat_assign IS INITIAL.
          ev_no_data_exist = 'No data exist for the input Material'.
          RETURN.
        ENDIF.

      ELSE.
        ev_no_data_exist = 'No data exist for the input Material'.
        RETURN.
      ENDIF.
    ENDIF.

    " Convert logs into base64
    IF lt_uda_logs IS NOT INITIAL.
      ev_log_base64 = prepare_base64_mat_del( lt_uda_logs ).
      CLEAR: lv_matnr,
             lv_matnr_high,
             lv_matnr1,
             lv_matnr_high1,
             lv_where,
             lt_mat_details.
      RETURN.
    ENDIF.

    " UDA Table Update
    DATA(lo_uda_excel_inst) = zcl_mda_uda_excel_util=>get_instance( ).
    ev_uda_table_upd_status = lo_uda_excel_inst->mat_assign_table_delete( it_mat_assign_id = lt_mat_assign  ).
  ENDMETHOD.

  METHOD delete_uda_details.
    DATA lt_uda_logs    TYPE gt_uda_del_logs.
    DATA lt_uda_id_db   TYPE zmda_uda_id_t.
    DATA lt_value_id_db TYPE zmda_uda_value_id_t.
    DATA lr_value_id    TYPE RANGE OF z_i_mda_uda_id_details-valudid.

    DATA(ls_uda_details) = is_uda_details.
    ls_uda_details-classification = to_upper( is_uda_details-classification ).

    IF it_uda_id IS NOT INITIAL.

      " Fetch the UDA ID and Value ID based on upload file.
      SELECT * FROM z_i_mda_uda_id_details
        FOR ALL ENTRIES IN @it_uda_id
        WHERE udaid             = @it_uda_id-udaid
          AND udaclassification = @ls_uda_details-classification
        INTO TABLE @DATA(lt_uda_id).
      IF sy-subrc IS INITIAL.

        SELECT * FROM z_i_mda_uda_value_id_details
          FOR ALL ENTRIES IN @lt_uda_id
          WHERE udaid = @lt_uda_id-udaid
          INTO TABLE @DATA(lt_uda_value_id).

        SELECT * FROM z_i_mda_mat_uda_assignment
          FOR ALL ENTRIES IN @lt_uda_id
          WHERE udaid = @lt_uda_id-udaid
          INTO TABLE @DATA(lt_mat_assign).

      ELSE.
        ev_no_data_exist = 'No data exist for the input UDA ID'.
        RETURN.
      ENDIF.

      LOOP AT it_uda_id INTO DATA(ls_uda_id).

        " Validate UDA ID
        IF NOT line_exists( lt_uda_id[ udaid = ls_uda_id-udaid ] ).
          APPEND VALUE #( udaid            = ls_uda_id-udaid
                          udaid_text       = ls_uda_id-udaid_text
                          uda_valueid      = ls_uda_id-uda_valueid
                          uda_valueid_text = ls_uda_id-uda_valueid_text
                          status           = |UDA ID { ls_uda_id-udaid } does not exist| )
                 TO lt_uda_logs.
          CLEAR ls_uda_id.
          CONTINUE.
        ENDIF.

        " Validate Value ID
        IF         ls_uda_id-uda_valueid IS NOT INITIAL
           AND NOT line_exists( lt_uda_value_id[ udaid      = ls_uda_id-udaid
                                                 udavalueid = ls_uda_id-uda_valueid ] ).
          APPEND VALUE #( udaid            = ls_uda_id-udaid
                          udaid_text       = ls_uda_id-udaid_text
                          uda_valueid      = ls_uda_id-uda_valueid
                          uda_valueid_text = ls_uda_id-uda_valueid_text
                          status           = |Value ID { ls_uda_id-uda_valueid } does not exist| &&
                                             |for UDA ID { ls_uda_id-udaid }| )
                 TO lt_uda_logs.
          CLEAR ls_uda_id.
          CONTINUE.
        ENDIF.

        " Validate Value Id already assigned to material.
        DATA(ls_material) = VALUE #( lt_mat_assign[ udaid = ls_uda_id-udaid ] OPTIONAL ).
        IF ls_material IS NOT INITIAL.
          APPEND VALUE #( udaid            = ls_uda_id-udaid
                          udaid_text       = ls_uda_id-udaid_text
                          uda_valueid      = ls_uda_id-uda_valueid
                          uda_valueid_text = ls_uda_id-uda_valueid_text
                          status           = |UDA ID { ls_uda_id-udaid } already assigned | &&
                                             |to Material { ls_material-material }| )
                 TO lt_uda_logs.
          CLEAR: ls_uda_id,
                 ls_material.
          CONTINUE.
        ENDIF.

        " Consider only value ID exist in database.
        LOOP AT it_uda_id INTO DATA(ls_uda_id_tmp) WHERE     udaid        = ls_uda_id-udaid
                                                         AND uda_valueid IS NOT INITIAL.

          IF line_exists( lt_uda_value_id[ udaid      = ls_uda_id-udaid
                                           udavalueid = ls_uda_id_tmp-uda_valueid ] ).
            APPEND VALUE #( sign   = 'I'
                            option = 'EQ'
                            low    = | { ls_uda_id_tmp-uda_valueid ALPHA = IN }| ) TO lr_value_id.
          ENDIF.
          CLEAR ls_uda_id_tmp.
        ENDLOOP.

        " Append UDA ID details for deletion.
        SELECT SINGLE * FROM @lt_uda_id AS udaid
          WHERE udaid = @ls_uda_id-udaid
          INTO @DATA(ls_uda_id_details).
        IF sy-subrc IS INITIAL.
          APPEND VALUE #( zudaid                = ls_uda_id_details-udaid
                          zudaid_text           = ls_uda_id_details-udaidtext
                          uda_type_details      = ls_uda_id_details-udatypedetails
                          uda_classification    = ls_uda_id_details-udaclassification
                          created_by            = ls_uda_id_details-createdby
                          created_at            = ls_uda_id_details-createdat
                          last_changed_by       = ls_uda_id_details-lastchangedby
                          last_changed_at       = ls_uda_id_details-lastchangedat
                          local_last_changed_at = ls_uda_id_details-locallastchangedat ) TO lt_uda_id_db.
        ENDIF.

        " Append Value ID details for deletion.
        SELECT * FROM @lt_uda_value_id AS valueid
          WHERE udaid       = @ls_uda_id-udaid
            AND udavalueid IN @lr_value_id
          INTO TABLE @DATA(lt_value_id_details).
        IF sy-subrc IS INITIAL.
          lt_value_id_db = VALUE #( BASE lt_value_id_db
                                    FOR ls_value_id_details IN lt_value_id_details
                                    ( zudaid                = ls_value_id_details-udaid
                                      zuda_valueid          = ls_value_id_details-udavalueid
                                      zuda_text             = ls_value_id_details-udatext
                                      created_by            = ls_value_id_details-createdby
                                      created_at            = ls_value_id_details-createdat
                                      last_changed_by       = ls_value_id_details-lastchangedby
                                      last_changed_at       = ls_value_id_details-lastchangedat
                                      local_last_changed_at = ls_value_id_details-locallastchangedat ) ).
        ENDIF.
        CLEAR: ls_uda_id,
               ls_material,
               lt_value_id_details,
               ls_uda_id_details.
      ENDLOOP.

    ELSE.

      " Fetch the UDA ID and Value ID based on selection parameter.
      ls_uda_details-udaid     = |{ ls_uda_details-udaid ALPHA = IN }|.
      ls_uda_details-udaidhigh = |{ ls_uda_details-udaidhigh ALPHA = IN }|.

      IF ls_uda_details-udaid IS NOT INITIAL AND ls_uda_details-udaidhigh IS NOT INITIAL.
        APPEND VALUE #( sign   = 'I'
                        option = 'BT'
                        low    = ls_uda_details-udaid
                        high   = ls_uda_details-udaidhigh ) TO lr_value_id.

      ELSEIF ls_uda_details-udaid IS INITIAL AND ls_uda_details-udaidhigh IS NOT INITIAL.

        APPEND VALUE #( sign   = 'I'
                        option = 'BT'
                        low    = ''
                        high   = ls_uda_details-udaidhigh ) TO lr_value_id.

      ELSEIF ls_uda_details-udaid IS NOT INITIAL AND ls_uda_details-udaidhigh IS INITIAL.

        APPEND VALUE #( sign   = 'I'
                        option = 'EQ'
                        low    = ls_uda_details-udaid ) TO lr_value_id.
      ENDIF.

      SELECT * FROM z_i_mda_uda_id
        WHERE udaid             IN @lr_value_id
          AND udaclassification  = @ls_uda_details-classification
        INTO TABLE @DATA(lt_uda_ids).
      IF sy-subrc IS INITIAL.

        SELECT * FROM z_i_mda_uda_value_id_details
          FOR ALL ENTRIES IN @lt_uda_ids
          WHERE udaid = @lt_uda_ids-udaid
          INTO TABLE @lt_uda_value_id.

        SELECT * FROM z_i_mda_mat_uda_assignment
          FOR ALL ENTRIES IN @lt_uda_ids
          WHERE udaid = @lt_uda_ids-udaid
          INTO TABLE @lt_mat_assign.

      ELSE.
        ev_no_data_exist = 'No data exist for the input UDA ID'.
        RETURN.
      ENDIF.

      LOOP AT lt_uda_ids INTO DATA(ls_uda_ids).

        " Validate Value Id already assigned to material.
        ls_material = VALUE #( lt_mat_assign[ udaid = ls_uda_ids-udaid ] OPTIONAL ).
        IF ls_material IS NOT INITIAL.
          APPEND VALUE #( udaid      = ls_uda_ids-udaid
                          udaid_text = ls_uda_ids-udaidtext
                          status     = |UDA ID { ls_uda_ids-udaid } already assigned | &&
                                       |to Material { ls_material-material }| )
                 TO lt_uda_logs.
          CLEAR: ls_uda_ids,
                 ls_material.
          CONTINUE.
        ENDIF.

        " Prepare UDA ID data update
        APPEND VALUE #( zudaid                = ls_uda_ids-udaid
                        zudaid_text           = ls_uda_ids-udaidtext
                        uda_type_details      = ls_uda_ids-udatypedetails
                        uda_classification    = ls_uda_ids-udaclassification
                        created_by            = ls_uda_ids-createdby
                        created_at            = ls_uda_ids-createdat
                        last_changed_by       = ls_uda_ids-lastchangedby
                        last_changed_at       = ls_uda_ids-lastchangedat
                        local_last_changed_at = ls_uda_ids-locallastchangedat ) TO lt_uda_id_db.

        " Prepare Value ID update against selected UDA ID.
        lt_value_id_db = VALUE #( BASE lt_value_id_db
                                  FOR ls_value_id_details IN lt_uda_value_id
                                  WHERE ( udaid = ls_uda_ids-udaid )
                                  ( zudaid                = ls_value_id_details-udaid
                                    zuda_valueid          = ls_value_id_details-udavalueid
                                    zuda_text             = ls_value_id_details-udatext
                                    created_by            = ls_value_id_details-createdby
                                    created_at            = ls_value_id_details-createdat
                                    last_changed_by       = ls_value_id_details-lastchangedby
                                    last_changed_at       = ls_value_id_details-lastchangedat
                                    local_last_changed_at = ls_value_id_details-locallastchangedat ) ).
      ENDLOOP.
    ENDIF.

    " Convert logs into base64
    IF lt_uda_logs IS NOT INITIAL.
      ev_log_base64 = prepare_base64_udaid_del( lt_uda_logs ).
      CLEAR: lt_uda_id,
             lt_mat_assign,
             lt_uda_value_id.
      RETURN.
    ENDIF.

    " UDA Table Update
    DATA(lo_uda_excel_inst) = zcl_mda_uda_excel_util=>get_instance( ).
    ev_uda_table_upd_status = lo_uda_excel_inst->uda_table_delete( it_uda_id   = lt_uda_id_db
                                                                   it_value_id = lt_value_id_db  ).
  ENDMETHOD.

  METHOD prepare_base64_mat_del.
    DATA lv_excel_str TYPE string.
    DATA lv_header    TYPE string.

    " Add header
    lv_header = |Generic Material,Variant Material,Plant,UDA ID,UDA Value ID,| &&
                |UDA Free Text,Status|.
    CONCATENATE lv_header cl_abap_char_utilities=>newline INTO lv_excel_str.

    " Add UDA ID Lines
    LOOP AT it_uda_logs INTO DATA(ls_upd_logs).
      CONCATENATE ls_upd_logs-material ls_upd_logs-material_var ls_upd_logs-plant ls_upd_logs-uda_id
                  ls_upd_logs-uda_value_id ls_upd_logs-uda_id_text ls_upd_logs-status
                  INTO DATA(lv_line) SEPARATED BY ','.
      CONCATENATE lv_excel_str lv_line cl_abap_char_utilities=>newline INTO lv_excel_str.
      CLEAR: lv_line,
             ls_upd_logs.
    ENDLOOP.

    IF lv_excel_str IS NOT INITIAL.
      DATA(lo_instance) = zcl_mda_uda_excel_util=>get_instance( ).
      rv_base64 = lo_instance->convert_base64( iv_input = lv_excel_str ).
    ENDIF.
  ENDMETHOD.

  METHOD prepare_base64_udaid_del.
    DATA lv_excel_str TYPE string.
    DATA lv_header    TYPE string.

    " Add header
    lv_header = 'UDA ID,UDA ID Description,UDA Value ID,UDA Value Description,Status'.
    CONCATENATE lv_header cl_abap_char_utilities=>newline INTO lv_excel_str.

    " Add UDA ID Lines
    LOOP AT it_uda_logs INTO DATA(ls_upd_logs).

        " Remove carriage return
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf IN ls_upd_logs-udaid_text WITH ''.
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf IN ls_upd_logs-uda_valueid_text WITH ''.

        " Remove line feed
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN ls_upd_logs-udaid_text WITH ''.
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN ls_upd_logs-uda_valueid_text WITH ''.

        " Remove tab characters
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>horizontal_tab IN ls_upd_logs-udaid_text WITH ''.
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>horizontal_tab IN ls_upd_logs-uda_valueid_text WITH ''.

        " Optional: remove any remaining non-printable characters
        REPLACE ALL OCCURRENCES OF REGEX '[^\x20-\x7E]' IN ls_upd_logs-udaid_text WITH ''.
        REPLACE ALL OCCURRENCES OF REGEX '[^\x20-\x7E]' IN ls_upd_logs-uda_valueid_text WITH ''.

      CONCATENATE ls_upd_logs-udaid ls_upd_logs-udaid_text ls_upd_logs-uda_valueid
                  ls_upd_logs-uda_valueid_text ls_upd_logs-status
                  INTO DATA(lv_line) SEPARATED BY ','.
      CONCATENATE lv_excel_str lv_line cl_abap_char_utilities=>newline INTO lv_excel_str.
      CLEAR: lv_line,
             ls_upd_logs.
    ENDLOOP.

    IF lv_excel_str IS NOT INITIAL.
      DATA(lo_instance) = zcl_mda_uda_excel_util=>get_instance( ).
      rv_base64 = lo_instance->convert_base64( iv_input = lv_excel_str ).
    ENDIF.
  ENDMETHOD.

  METHOD prepare_uda_mat_automation.
    DATA lv_uda_desc TYPE c LENGTH 60.

    DATA(lo_util) = zcl_mda_uda_excel_util=>get_instance( ).
    DATA(lt_parameters) = it_parameters.
    DELETE lt_parameters WHERE actioncode <> 'UDA_AUTO_DERIVATION_RULE'.
    GET TIME STAMP FIELD DATA(lv_utc_tstmp).

    " OUNASS Main Color UDA.
    DATA(ls_parameter) = VALUE #( it_parameters[ actioncode   = 'UDA_AUTO_DERIVATION_RULE'
                                                 propname1    = 'OUNASS_MAIN_COLOUR'
                                                 propname3    = 'ACTIVE_INACTIVE'
                                                 propertyval3 = 'ACTIVE' ] OPTIONAL ).

    IF ls_parameter IS NOT INITIAL.
      DELETE lt_parameters WHERE propname1 <> 'OUNASS_MAIN_COLOUR'.

      " Get the color code value from material master
      lo_util->materaial_read( EXPORTING iv_matnr          = is_mat_assign-zvarmat
                               IMPORTING es_mara           = DATA(ls_mara)
                                         et_value_assigned = DATA(lt_value_assigned) ).

      DATA(lv_color) = VALUE #( lt_value_assigned[ atnam = ls_parameter-propertyval4 ]-atwtb OPTIONAL ).
*                                                   atwrt = ls_mara-color ]-atwtb OPTIONAL ).
      lv_uda_desc = |{ lv_color }|.
      CONDENSE lv_uda_desc NO-GAPS.

      LOOP AT lt_parameters INTO DATA(ls_parameters).
        IF ls_parameters-propertyval2 = iv_classification OR ls_parameters-propertyval2 = 'ALL'.
          APPEND VALUE #( matnr        = is_mat_assign-matnr
                          zvarmat      = is_mat_assign-zvarmat
                          vkorg        = is_mat_assign-vkorg
                          vtweg        = is_mat_assign-vtweg
                          werks        = is_mat_assign-werks
                          zudaid       = ls_parameters-propertyval1
                          zuda_id_text = lv_uda_desc
                          created_by   = sy-uname
                          created_at   = lv_utc_tstmp ) TO ct_mat_assign.
        ENDIF.
        CLEAR ls_parameters.
      ENDLOOP.

      lt_parameters = it_parameters.
    ENDIF.

    " Studio Bridge UDA.
    ls_parameter = VALUE #( it_parameters[ actioncode   = 'UDA_AUTO_DERIVATION_RULE'
                                           propname1    = 'STUDIO_BRIDGE'
                                           propname3    = 'ACTIVE_INACTIVE'
                                           propertyval3 = 'ACTIVE' ] OPTIONAL ).
    IF ls_parameter IS NOT INITIAL.
      DELETE lt_parameters WHERE propname1 <> 'STUDIO_BRIDGE'.

      " Get the color code value from material master
      IF ls_mara IS INITIAL.
        lo_util->materaial_read( EXPORTING iv_matnr          = is_mat_assign-zvarmat
                                 IMPORTING es_mara           = ls_mara
                                           et_value_assigned = lt_value_assigned ).
      ENDIF.

      lv_color = VALUE #( lt_value_assigned[ atnam = ls_parameter-propertyval4 ]-atwtb OPTIONAL ).
*                                                   atwrt = ls_mara-color ]-atwtb OPTIONAL ).
      lv_uda_desc = |{ is_mat_assign-matnr ALPHA = OUT }{ lv_color }|.
      CONDENSE lv_uda_desc NO-GAPS.

      LOOP AT lt_parameters INTO ls_parameters.
        IF ls_parameters-propertyval2 = iv_classification OR ls_parameters-propertyval2 = 'ALL'.
          APPEND VALUE #( matnr        = is_mat_assign-matnr
                          zvarmat      = is_mat_assign-zvarmat
                          vkorg        = is_mat_assign-vkorg
                          vtweg        = is_mat_assign-vtweg
                          werks        = is_mat_assign-werks
                          zudaid       = ls_parameters-propertyval1
                          zuda_id_text = lv_uda_desc
                          created_by   = sy-uname
                          created_at   = lv_utc_tstmp ) TO ct_mat_assign.
        ENDIF.
        CLEAR ls_parameters.
      ENDLOOP.

      lt_parameters = it_parameters.
    ENDIF.

    " Mother Reference UDA.
    ls_parameter = VALUE #( it_parameters[ actioncode   = 'UDA_AUTO_DERIVATION_RULE'
                                           propname1    = 'MOTHER_REFERENCE'
                                           propname3    = 'ACTIVE_INACTIVE'
                                           propertyval3 = 'ACTIVE' ] OPTIONAL ).
    IF ls_parameter IS NOT INITIAL AND is_mat_assign-vkorg IS NOT INITIAL AND is_mat_assign-vtweg IS NOT INITIAL.
      DELETE lt_parameters WHERE propname1 <> 'MOTHER_REFERENCE'.

      DATA(lv_description) = fetch_product_hierarchy( iv_product   = is_mat_assign-zvarmat
                                                      iv_sales_org = is_mat_assign-vkorg
                                                      iv_dist_chnl = is_mat_assign-vtweg
                                                      is_parameter = ls_parameter ).
      IF lv_description IS NOT INITIAL.
        lv_uda_desc = |{ is_mat_assign-matnr ALPHA = OUT }{ lv_description }|.
        CONDENSE lv_uda_desc NO-GAPS.

        LOOP AT lt_parameters INTO ls_parameters.
          IF ls_parameters-propertyval2 = iv_classification OR ls_parameters-propertyval2 = 'ALL'.
            APPEND VALUE #( matnr        = is_mat_assign-matnr
                            zvarmat      = is_mat_assign-zvarmat
                            vkorg        = is_mat_assign-vkorg
                            vtweg        = is_mat_assign-vtweg
                            werks        = is_mat_assign-werks
                            zudaid       = ls_parameters-propertyval1
                            zuda_id_text = lv_uda_desc
                            created_by   = sy-uname
                            created_at   = lv_utc_tstmp ) TO ct_mat_assign.
          ENDIF.
          CLEAR ls_parameters.
        ENDLOOP.
      ENDIF.
    ENDIF.

    CLEAR: ls_mara,
           lt_parameters,
           lv_uda_desc,
           lv_description,
           ls_parameters,
           ls_parameter,
           lv_color.
  ENDMETHOD.

  METHOD fetch_product_hierarchy.
    DATA lv_table_name TYPE string.
    DATA lv_field_name TYPE string.
    DATA lv_where      TYPE string.
    DATA lv_hier_node  TYPE c LENGTH 18.

    DATA(lo_util) = zcl_mda_uda_excel_util=>get_instance( ).
    " Consider only Active Hierarchy ID for the given product
    SELECT SINGLE Product,
                  HierarchyID,
                  HierarchyNode,
                  SalesOrganization,
                  DistributionChannel
      FROM z_i_mda_hier_product
      WHERE Product             = @iv_product
        AND SalesOrganization   = @iv_sales_org
        AND DistributionChannel = @iv_dist_chnl
        AND Status              = '02'
      INTO @DATA(ls_hier_product).
    IF sy-subrc IS NOT INITIAL.
      RETURN.
    ENDIF.

    " Fetch the dynamic Table and Field Name from Parameter table.
    SPLIT is_parameter-propname4 AT '-' INTO lv_table_name lv_field_name.
    lv_table_name = |{ lv_table_name }|.

    " build dynamic where clause.
    lv_where = |NODE = '{ ls_hier_product-HierarchyNode }' AND  HIER_ID = '{ ls_hier_product-HierarchyID }' AND | &&
               |VKORG = '{ ls_hier_product-SalesOrganization }' AND VTWEG = '{ ls_hier_product-DistributionChannel }'|.

    IF lv_field_name IS INITIAL OR lv_field_name IS INITIAL.
      RETURN.
    ENDIF.

    " Fetch the dynamic Hierarchy Node for the Product
    lo_util->get_dynamic_table_data( EXPORTING iv_table_name = lv_table_name
                                               iv_field_name = lv_field_name
                                               iv_where      = lv_where
                                     IMPORTING rv_data       = lv_hier_node ).
    IF lv_hier_node IS NOT INITIAL.

      lv_table_name = |{ is_parameter-propertyval4 }|.

      " build dynamic where clause.
      lv_where = |SPRAS = '{ sy-langu }' AND NODE = '{ lv_hier_node }' AND | &&
                 |HIER_ID = '{ ls_hier_product-HierarchyID }'|.

      " Hierarchy description.
      lv_field_name = 'LTEXT'.
      lo_util->get_dynamic_table_data( EXPORTING iv_table_name = lv_table_name
                                                 iv_field_name = lv_field_name
                                                 iv_where      = lv_where
                                       IMPORTING rv_data       = rv_description ).
    ENDIF.
  ENDMETHOD.

ENDCLASS.
