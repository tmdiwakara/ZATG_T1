*&-------------------------------------------------------------------------------*
*& Enhancement: Enhancement Framework Utility.               *
*&-------------------------------------------------------------------------------*
*& Title        :  Enhancement Framework Utility
*& Item Ref     :  ABAP Utility
*& Date         :  07-Mar-2025
*& Author       :  Thushara Samaradiwakara / TM6389
*&-------------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                               *
*&-------------------------------------------------------------------------------*
*& Date         Programmer    Request #     Description                          *
*&-------------------------------------------------------------------------------*
*& 12-Feb-2025  TM6389        DS4K900583    DEV:ABAP-Enhancement Framework
*&-------------------------------------------------------------------------------*
CLASS zcl_enhfrmwrk_utils DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CONSTANTS gc_pk_flds_1           TYPE int4           VALUE 1.
    CONSTANTS gc_pk_flds_2           TYPE int4           VALUE 2.
    CONSTANTS gc_pk_flds_3           TYPE int4           VALUE 3.
    CONSTANTS gc_pk_flds_4           TYPE int4           VALUE 4.
    CONSTANTS gc_pk_flds_5           TYPE int4           VALUE 5.

    TYPES:
      BEGIN OF ts_enh_head,
        enhid  TYPE zca_enhid,
        active TYPE c LENGTH 1,
      END OF ts_enh_head .
    TYPES:
      tt_enh_head TYPE HASHED TABLE OF ts_enh_head WITH UNIQUE KEY enhid .

    TYPES:
      BEGIN OF ts_enh_item,
        enhid  TYPE    zca_enhid,
        seqno  TYPE    c LENGTH 4,
        flt1   TYPE    zca_flt,
        fltv1  TYPE    zca_fltv,
        flt2   TYPE    zca_flt,
        fltv2  TYPE    zca_fltv,
        flt3   TYPE    zca_flt,
        fltv3  TYPE    zca_fltv,
        flt4   TYPE    zca_flt,
        fltv4  TYPE    zca_fltv,
        flt5   TYPE    zca_flt,
        fltv5  TYPE    zca_fltv,
        active TYPE    c LENGTH 1,
      END OF ts_enh_item .
    TYPES:
      tt_enh_item TYPE TABLE OF ts_enh_item .

    CLASS-DATA gt_enh_head TYPE tt_enh_head .
    CLASS-DATA gs_enh_head TYPE ts_enh_head .
    CLASS-DATA gt_enh_item TYPE tt_enh_item .

    "! <p class="shorttext synchronized" lang="en"></p>
    "!
    "! @parameter im_enhid | <p class="shorttext synchronized" lang="en"></p>
    "! @parameter im_para | <p class="shorttext synchronized" lang="en"></p>
    "! @parameter iv_pk_fields | <p class="shorttext synchronized" lang="en"></p>
    "! @parameter iv_return_results | <p class="shorttext synchronized" lang="en"></p>
    "! @parameter et_values | <p class="shorttext synchronized" lang="en"></p>
    "! @parameter rv_success | <p class="shorttext synchronized" lang="en"></p>
    CLASS-METHODS validate_input
      IMPORTING
        VALUE(im_enhid)    TYPE zca_enhid
        !im_para           TYPE tt_enh_item OPTIONAL
        !iv_pk_fields      TYPE int4 DEFAULT 5
        !iv_return_results TYPE abap_boolean DEFAULT ''
      EXPORTING
        !et_values         TYPE tt_enh_item
      RETURNING
        VALUE(rv_success)  TYPE abap_boolean .
  PROTECTED SECTION.
  PRIVATE SECTION.
    CLASS-METHODS fetch_enh_head
      IMPORTING
        !iv_enhid TYPE zca_enhid .
    CLASS-METHODS fetch_enh_items
      IMPORTING
        !iv_enhid TYPE zca_enhid .
    CLASS-METHODS check_enh_head
      IMPORTING
        VALUE(ip_enhid)  TYPE zca_enhid
        it_items         TYPE tt_enh_item
      EXPORTING
        VALUE(ep_status) TYPE abap_boolean .
    CLASS-METHODS check_enh_item
      IMPORTING
        VALUE(ip_enhid)    TYPE zca_enhid
        it_items           TYPE tt_enh_item
        !iv_return_results TYPE abap_boolean DEFAULT ''
        !iv_pk_fields      TYPE int4 DEFAULT 5
      EXPORTING
        VALUE(ep_status)   TYPE abap_boolean "XFELD
        !et_values         TYPE tt_enh_item
      EXCEPTIONS
        invalid_pk_count.

ENDCLASS.



CLASS zcl_enhfrmwrk_utils IMPLEMENTATION.

  METHOD fetch_enh_head.
    IF gt_enh_head[] IS INITIAL.
      SELECT enhid, active
        FROM zca_enh_header
        WHERE enhid = @iv_enhid
        INTO TABLE @gt_enh_head.
      SORT gt_enh_head BY enhid.
    ELSEIF NOT line_exists( gt_enh_head[ enhid = iv_enhid ] ).
      SELECT enhid, active
        FROM zca_enh_header
        WHERE enhid = @iv_enhid
        APPENDING TABLE @gt_enh_head.
    ENDIF.
  ENDMETHOD.

  METHOD fetch_enh_items.
    IF gt_enh_item[] IS INITIAL.
      SELECT enhid,'1' AS seqno, flt1, fltv1, flt2, fltv2,
             flt3, fltv3, flt4, fltv4, flt5, fltv5, active
        FROM zca_enh_detail
        WHERE enhid = @iv_enhid
        INTO TABLE @gt_enh_item.
      SORT gt_enh_item
        BY  enhid   ASCENDING
            flt1    ASCENDING
            fltv1   ASCENDING
            flt2    ASCENDING
            fltv2   ASCENDING
            flt3    ASCENDING
            fltv3   ASCENDING
            flt4    ASCENDING
            fltv4   ASCENDING
            flt5    ASCENDING
            fltv5   ASCENDING
            active  ASCENDING.
    ELSEIF NOT line_exists( gt_enh_item[ enhid = iv_enhid ] ).
      SELECT enhid,'1' AS seqno, flt1, fltv1, flt2, fltv2,
             flt3, fltv3, flt4, fltv4, flt5, fltv5, active
        FROM zca_enh_detail
        WHERE enhid = @iv_enhid
        APPENDING TABLE @gt_enh_item.
      SORT gt_enh_item
        BY  enhid   ASCENDING
            flt1    ASCENDING
            fltv1   ASCENDING
            flt2    ASCENDING
            fltv2   ASCENDING
            flt3    ASCENDING
            fltv3   ASCENDING
            flt4    ASCENDING
            fltv4   ASCENDING
            flt5    ASCENDING
            fltv5   ASCENDING
            active  ASCENDING.
    ENDIF.
  ENDMETHOD.

  METHOD check_enh_head.
    IF ip_enhid IS NOT INITIAL.
      IF gs_enh_head-enhid  = ip_enhid. "AND gt_enh_item[] IS INITIAL.
        ep_status = gs_enh_head-active.
        IF gs_enh_head-active = abap_true AND it_items[] IS NOT INITIAL.
          zcl_enhfrmwrk_utils=>fetch_enh_items( EXPORTING iv_enhid = ip_enhid ).
        ENDIF.
      ELSE.
        zcl_enhfrmwrk_utils=>fetch_enh_head( EXPORTING iv_enhid = ip_enhid ).
        ASSIGN gt_enh_head[ enhid = ip_enhid ]
          TO FIELD-SYMBOL(<lf_enh_head>).

        IF <lf_enh_head> IS ASSIGNED.
          gs_enh_head = CORRESPONDING #( <lf_enh_head> ).
          ep_status = gs_enh_head-active.
          IF it_items[] IS NOT INITIAL AND gs_enh_head-active = abap_true.
            zcl_enhfrmwrk_utils=>fetch_enh_items( EXPORTING iv_enhid = ip_enhid ).
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD check_enh_item.

    DATA: lv_failedcount    TYPE i, "abap.int,
          lv_passedcount    TYPE i, "abap.int.
          lt_items_eligible TYPE tt_enh_item.

    ep_status = abap_false.
*    SORT it_items BY flt1 fltv1 flt2 fltv2 flt3 fltv3 flt4 fltv4 flt5 fltv5. Already Sorted

    LOOP AT it_items ASSIGNING FIELD-SYMBOL(<lf_item>).
      CASE iv_pk_fields.
        WHEN zcl_enhfrmwrk_utils=>gc_pk_flds_5.  "5
          LOOP AT gt_enh_item
            ASSIGNING FIELD-SYMBOL(<lf_enh_item>)
            WHERE enhid = ip_enhid         AND
*                 seqno = '1'
                  flt1  = <lf_item>-flt1   AND
                  fltv1 = <lf_item>-fltv1  AND
                  flt2  = <lf_item>-flt2   AND
                  fltv2 = <lf_item>-fltv2  AND
                  flt3  = <lf_item>-flt3   AND
                  fltv3 = <lf_item>-fltv3  AND
                  flt4  = <lf_item>-flt4   AND
                  fltv4 = <lf_item>-fltv4  AND
                  flt5  = <lf_item>-flt5   AND
                  fltv5 = <lf_item>-fltv5.
            APPEND INITIAL LINE TO lt_items_eligible ASSIGNING FIELD-SYMBOL(<lf_items_eligble>).
            IF <lf_items_eligble> IS ASSIGNED.
              <lf_items_eligble>  = <lf_enh_item>.
              UNASSIGN <lf_items_eligble>.
            ENDIF.
          ENDLOOP.

        WHEN zcl_enhfrmwrk_utils=>gc_pk_flds_4.  "4.
          LOOP AT gt_enh_item
            ASSIGNING <lf_enh_item>
            WHERE enhid = ip_enhid         AND
*                 seqno = '1'
                  flt1  = <lf_item>-flt1   AND
                  fltv1 = <lf_item>-fltv1  AND
                  flt2  = <lf_item>-flt2   AND
                  fltv2 = <lf_item>-fltv2  AND
                  flt3  = <lf_item>-flt3   AND
                  fltv3 = <lf_item>-fltv3  AND
                  flt4  = <lf_item>-flt4   AND
                  fltv4 = <lf_item>-fltv4.
            APPEND INITIAL LINE TO lt_items_eligible ASSIGNING <lf_items_eligble>.
            IF <lf_items_eligble> IS ASSIGNED.
              <lf_items_eligble>  = <lf_enh_item>.
              UNASSIGN <lf_items_eligble>.
            ENDIF.
          ENDLOOP.

        WHEN zcl_enhfrmwrk_utils=>gc_pk_flds_3.  "3.
          LOOP AT gt_enh_item
            ASSIGNING <lf_enh_item>
            WHERE enhid = ip_enhid         AND
*                 seqno = '1'
                  flt1  = <lf_item>-flt1   AND
                  fltv1 = <lf_item>-fltv1  AND
                  flt2  = <lf_item>-flt2   AND
                  fltv2 = <lf_item>-fltv2  AND
                  flt3  = <lf_item>-flt3   AND
                  fltv3 = <lf_item>-fltv3.
            APPEND INITIAL LINE TO lt_items_eligible ASSIGNING <lf_items_eligble>.
            IF <lf_items_eligble> IS ASSIGNED.
              <lf_items_eligble>  = <lf_enh_item>.
              UNASSIGN <lf_items_eligble>.
            ENDIF.
          ENDLOOP.

        WHEN zcl_enhfrmwrk_utils=>gc_pk_flds_2.  "2.
          LOOP AT gt_enh_item
            ASSIGNING <lf_enh_item>
            WHERE enhid = ip_enhid         AND
*                 seqno = '1'
                  flt1  = <lf_item>-flt1   AND
                  fltv1 = <lf_item>-fltv1  AND
                  flt2  = <lf_item>-flt2   AND
                  fltv2 = <lf_item>-fltv2.
            APPEND INITIAL LINE TO lt_items_eligible ASSIGNING <lf_items_eligble>.
            IF <lf_items_eligble> IS ASSIGNED.
              <lf_items_eligble>  = <lf_enh_item>.
              UNASSIGN <lf_items_eligble>.
            ENDIF.
          ENDLOOP.
        WHEN zcl_enhfrmwrk_utils=>gc_pk_flds_1.   "1.
          LOOP AT gt_enh_item
            ASSIGNING <lf_enh_item>
            WHERE enhid = ip_enhid         AND
                  flt1  = <lf_item>-flt1   AND
                  fltv1 = <lf_item>-fltv1.
            APPEND INITIAL LINE TO lt_items_eligible ASSIGNING <lf_items_eligble>.
            IF <lf_items_eligble> IS ASSIGNED.
              <lf_items_eligble>  = <lf_enh_item>.
              UNASSIGN <lf_items_eligble>.
            ENDIF.
          ENDLOOP.
        WHEN OTHERS.
          RAISE invalid_pk_count.   "Invalid Primary Key Count
      ENDCASE.

      IF lt_items_eligible[] IS NOT INITIAL.
        LOOP AT lt_items_eligible ASSIGNING <lf_items_eligble>.
          IF <lf_items_eligble>-active = abap_true.
            lv_passedcount += 1.
            IF iv_return_results IS NOT INITIAL.
              APPEND INITIAL LINE TO et_values ASSIGNING FIELD-SYMBOL(<lf_values>).
              IF <lf_values> IS ASSIGNED.
                <lf_values> = <lf_items_eligble>.
                UNASSIGN <lf_values>.
              ENDIF.
            ENDIF.
          ELSE.
            lv_failedcount += 1.
          ENDIF.
        ENDLOOP.  "[LT_ITEMS_ELIGIBLE]

      ELSE. "No Matching Entry Found!
        lv_failedcount += 1.
      ENDIF.
      IF <lf_enh_item> IS ASSIGNED.
        UNASSIGN <lf_enh_item>.
      ENDIF.
    ENDLOOP.  "[IT_ITEMS]

    IF iv_return_results IS INITIAL AND iv_pk_fields = zcl_enhfrmwrk_utils=>gc_pk_flds_5.
      IF lv_passedcount > 0 AND lv_failedcount = 0.
        ep_status = abap_true.
      ELSE.
        ep_status = abap_false.
      ENDIF.
    ELSEIF iv_return_results IS NOT INITIAL AND iv_pk_fields < zcl_enhfrmwrk_utils=>gc_pk_flds_5.
      IF lv_passedcount > 0.
        ep_status = abap_true.
      ELSE.
        ep_status = abap_false.
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD validate_input.
    rv_success = abap_false.  "[SETTING DEFAULT result as ABAP_FALSE/FAILED]

    zcl_enhfrmwrk_utils=>check_enh_head(
      EXPORTING
        ip_enhid  = im_enhid
        it_items  = im_para
      IMPORTING
        ep_status = DATA(lv_status)
        ).

    IF lv_status = abap_true.
      IF im_para[] IS NOT INITIAL.
        zcl_enhfrmwrk_utils=>check_enh_item(
          EXPORTING
            ip_enhid          = im_enhid
            it_items          = im_para
            iv_return_results = iv_return_results
            iv_pk_fields      = iv_pk_fields
          IMPORTING
            ep_status         = lv_status
            et_values         = et_values
            ).
      ENDIF.
      rv_success = lv_status.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
