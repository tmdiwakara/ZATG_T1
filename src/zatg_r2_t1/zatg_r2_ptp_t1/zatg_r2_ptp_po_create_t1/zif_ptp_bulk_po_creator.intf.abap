INTERFACE zif_ptp_bulk_po_creator
  PUBLIC.

  METHODS set_po_data
    IMPORTING
      !VALUE(io_po_orders) TYPE zptpbulkpocreate_t.

  METHODS create_pos.

  METHODS is_commitfailed
    RETURNING
      VALUE(rv_status) TYPE abap_bool.

  METHODS get_failedpodata
    RETURNING
      VALUE(ro_po_orders) TYPE zptpbulkpocreate_t.

  METHODS get_createdpodata
    RETURNING
      VALUE(ro_po_orders) TYPE zptpbulkpocreate_t.

  METHODS cleanup.

  METHODS get_atp_check
    IMPORTING
      !iv_matnr     TYPE matnr
      !iv_werks     TYPE werks_d
    RETURNING
      VALUE(rv_qty) TYPE kwmeng.

ENDINTERFACE.
