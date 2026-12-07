INTERFACE zkof6_if_order_repository
  PUBLIC.

  TYPES ty_order_id_range TYPE RANGE OF zkof6_d_order_h-order_id.
  TYPES ty_user_range TYPE RANGE OF zkof6_d_order_h-created_by.
  TYPES ty_date_range TYPE RANGE OF zkof6_d_order_h-order_date.


  METHODS get_orders_for_report
    IMPORTING
      status_range  TYPE zkof6_t_range_status
      order_id      TYPE ty_order_id_range
      user          TYPE ty_user_range
      date          TYPE ty_date_range
    RETURNING
      VALUE(result) TYPE zkof6_t_order_display.

  METHODS get_order_header
    IMPORTING
              order_id      TYPE zkof6_order_id
    RETURNING VALUE(result) TYPE zkof6_d_order_h
    RAISING
              zkof6_cx_query_no_result.

  METHODS get_order_item_quantities
    IMPORTING
              order_id      TYPE zkof6_order_id
    RETURNING VALUE(result) TYPE zkof6_cl_order=>item_table.

ENDINTERFACE.
