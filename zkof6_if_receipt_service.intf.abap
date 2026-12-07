INTERFACE zkof6_if_receipt_service
  PUBLIC .

  METHODS handle_apply
    IMPORTING
              order_id      TYPE zkof6_order_id
    RETURNING VALUE(result) TYPE zkof6_s_order
    RAISING
              zkof6_cx_error.

  METHODS handle_check
    IMPORTING
              product_id    TYPE zkof6_product_id OPTIONAL
              product_name  TYPE zkof6_product_name OPTIONAL
    RETURNING VALUE(result) TYPE zkof6_s_product
    RAISING
              zkof6_cx_error.

  METHODS handle_add_item
    IMPORTING
              product_id    TYPE zkof6_product_id
              quantity      TYPE zkof6_item_qty
              unit          TYPE zkof6_unit
    RETURNING VALUE(result) TYPE i
    RAISING
              zkof6_cx_error.

  METHODS get_products_for_f4
    RETURNING VALUE(result) TYPE zkof6_if_product_repository=>f4_products
    RAISING
              zkof6_cx_error.

  METHODS handle_submit
    RAISING
      zkof6_cx_error.

  METHODS handle_exit.

ENDINTERFACE.
