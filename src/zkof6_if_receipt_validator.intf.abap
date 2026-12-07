INTERFACE zkof6_if_receipt_validator
  PUBLIC .

  METHODS validate_on_order_apply
    IMPORTING
              order_status TYPE zkof6_order_status
    RAISING   zkof6_cx_validation.

  METHODS validate_on_product_check
    IMPORTING
              product_id   TYPE zkof6_product_id
              product_name TYPE zkof6_product_name
              order        TYPE REF TO zkof6_cl_order
    RAISING   zkof6_cx_validation.

  METHODS validate_on_product_add
    IMPORTING
              product_id             TYPE zkof6_product_id
              checked_product        TYPE zkof6_s_product
              item_quantity          TYPE zkof6_item_qty
              already_added_quantity TYPE zkof6_item_qty
              remaining_quantity     TYPE zkof6_remaining_qty
    RAISING   zkof6_cx_validation.

  METHODS validate_on_submit_before_lock
    IMPORTING
              order   TYPE REF TO zkof6_cl_order
              receipt TYPE REF TO zkof6_cl_receipt
    RAISING   zkof6_cx_validation.

  METHODS validate_on_submit_after_lock
    IMPORTING
              order   TYPE REF TO zkof6_cl_order
              receipt TYPE REF TO zkof6_cl_receipt
    RAISING   zkof6_cx_validation.

  METHODS validate_on_get_f4
    IMPORTING
              order TYPE REF TO zkof6_cl_order
    RAISING   zkof6_cx_validation.

  METHODS validate_order_applied
    IMPORTING order TYPE REF TO zkof6_cl_order
    RAISING   zkof6_cx_validation.

ENDINTERFACE.
