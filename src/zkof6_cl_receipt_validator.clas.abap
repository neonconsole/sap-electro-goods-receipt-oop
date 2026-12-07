CLASS zkof6_cl_receipt_validator DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES zkof6_if_receipt_validator.

  PROTECTED SECTION.
  PRIVATE SECTION.
    METHODS validate_not_completed
      IMPORTING order_status TYPE zkof6_order_status
      RAISING   zkof6_cx_validation.
    METHODS validate_product_input
      IMPORTING
                product_id   TYPE zkof6_product_id
                product_name TYPE zkof6_product_name
      RAISING   zkof6_cx_validation.
    METHODS validate_product_checked
      IMPORTING
                checked_product TYPE zkof6_s_product
                product_id      TYPE zkof6_product_id
      RAISING   zkof6_cx_validation.
    METHODS validate_product_quantity
      IMPORTING
                item_quantity          TYPE zkof6_item_qty
                already_added_quantity TYPE zkof6_item_qty
                remaining_quantity     TYPE zkof6_remaining_qty
      RAISING   zkof6_cx_validation.
ENDCLASS.


CLASS zkof6_cl_receipt_validator IMPLEMENTATION.

  METHOD validate_not_completed.
    IF order_status = zkof6_cl_order_status=>completed.
      RAISE EXCEPTION NEW zkof6_cx_validation( textid = zkof6_cx_validation=>order_completed ).
    ENDIF.
  ENDMETHOD.

  METHOD zkof6_if_receipt_validator~validate_order_applied.
    IF order IS NOT BOUND.
      RAISE EXCEPTION NEW zkof6_cx_validation( textid = zkof6_cx_validation=>order_not_applied ).
    ENDIF.
  ENDMETHOD.

  METHOD validate_product_input.
    IF product_id IS INITIAL AND product_name IS INITIAL.
      RAISE EXCEPTION NEW zkof6_cx_validation( textid = zkof6_cx_validation=>product_input_empty ).
    ENDIF.
  ENDMETHOD.

  METHOD validate_product_checked.
    IF checked_product IS INITIAL OR checked_product-product_id <> product_id.
      RAISE EXCEPTION NEW zkof6_cx_validation( textid = zkof6_cx_validation=>product_not_checked ).
    ENDIF.
  ENDMETHOD.

  METHOD validate_product_quantity.
    IF remaining_quantity < item_quantity + already_added_quantity.
      RAISE EXCEPTION NEW zkof6_cx_validation( textid = zkof6_cx_validation=>product_quantity_too_big ).
    ELSEIF item_quantity <= 0.
      RAISE EXCEPTION NEW zkof6_cx_validation( textid = zkof6_cx_validation=>product_quantity_zero_or_neg ).
    ENDIF.
  ENDMETHOD.

  METHOD zkof6_if_receipt_validator~validate_on_order_apply.
    validate_not_completed( order_status ).
  ENDMETHOD.

  METHOD zkof6_if_receipt_validator~validate_on_product_add.
    validate_product_checked( checked_product = checked_product
                            product_id = product_id ).
    validate_product_quantity( item_quantity = item_quantity
                               already_added_quantity = already_added_quantity
                               remaining_quantity = remaining_quantity ).
  ENDMETHOD.

  METHOD zkof6_if_receipt_validator~validate_on_product_check.
    zkof6_if_receipt_validator~validate_order_applied( order ).
    validate_product_input(
                        product_id = product_id
                        product_name = product_name ).
  ENDMETHOD.

  METHOD zkof6_if_receipt_validator~validate_on_get_f4.
    zkof6_if_receipt_validator~validate_order_applied( order ).
  ENDMETHOD.

  METHOD zkof6_if_receipt_validator~validate_on_submit_before_lock.
    zkof6_if_receipt_validator~validate_order_applied( order ).

    IF receipt->get_receipt_items(  ) IS INITIAL.
      RAISE EXCEPTION NEW zkof6_cx_validation( textid = zkof6_cx_validation=>no_items_in_receipt ).
    ENDIF.
  ENDMETHOD.

  METHOD zkof6_if_receipt_validator~validate_on_submit_after_lock.
    LOOP AT receipt->get_receipt_items(  ) INTO DATA(item).
      DATA(remaining) = order->get_remaining_quantity( item-product_id ).
      DATA(added) = receipt->get_quantity_of( item-product_id ).

      IF added > remaining.
        RAISE EXCEPTION NEW zkof6_cx_validation( textid = zkof6_cx_validation=>product_quantity_too_big ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
