INTERFACE zkof6_if_receipt_view
  PUBLIC .

  METHODS show_order
    IMPORTING
      order_data TYPE zkof6_s_order
    CHANGING
      order      TYPE zkof6_s_order.

  METHODS show_product
    IMPORTING
      product_data TYPE zkof6_s_product
    CHANGING
      product      TYPE zkof6_s_product.

  METHODS show_item_count
    IMPORTING
      item_count       TYPE i
    CHANGING
      added_item_count TYPE i.

  METHODS show_product_f4
    IMPORTING
      products TYPE zkof6_if_product_repository=>f4_products
    RAISING
      zkof6_cx_f4_error.

  METHODS clear_screen
    CHANGING
      order            TYPE zkof6_s_order
      product          TYPE zkof6_s_product
      added_item_count TYPE i.

  METHODS clear_screen_product
    CHANGING
      product TYPE zkof6_s_product.

  METHODS show_message
    IMPORTING message      TYPE string
              message_type TYPE c.

  METHODS show_error
    IMPORTING error TYPE REF TO zkof6_cx_error.

ENDINTERFACE.
