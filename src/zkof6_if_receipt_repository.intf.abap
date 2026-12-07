INTERFACE zkof6_if_receipt_repository
  PUBLIC .

  METHODS get_received_qty_by_product
    IMPORTING
      order_id      TYPE zkof6_order_id
      product_id    TYPE zkof6_product_id
    RETURNING
      VALUE(result) TYPE zkof6_received_qty.

  METHODS get_next_receipt_id
    RETURNING VALUE(result) TYPE zkof6_receipt_id
    RAISING   zkof6_cx_error.

  METHODS post
    IMPORTING
      receipt_items TYPE zkof6_t_recp_i
      receipt       TYPE zkof6_d_recp_h
      order_status  TYPE zkof6_order_status.

ENDINTERFACE.
