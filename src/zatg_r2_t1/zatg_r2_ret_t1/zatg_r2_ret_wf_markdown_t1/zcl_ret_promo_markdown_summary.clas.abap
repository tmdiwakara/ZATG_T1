CLASS zcl_ret_promo_markdown_summary DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb.
    CLASS-METHODS: getitemindex FOR TABLE FUNCTION z_i_ret_markdownevntitm_index.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_ret_promo_markdown_summary IMPLEMENTATION.
  METHOD getitemindex BY DATABASE FUNCTION FOR HDB LANGUAGE SQLSCRIPT
  OPTIONS READ-ONLY USING zrtl_mark_prm_it.

    RETURN select mandt as Client, event_id as eventid, zprice_plan as priceplan,
    roW_NUMBER ( ) OVER ( pARTITION BY event_id ORDER BY event_id ) as rowindex
    from zrtl_mark_prm_it;

  ENDMETHOD.

ENDCLASS.
