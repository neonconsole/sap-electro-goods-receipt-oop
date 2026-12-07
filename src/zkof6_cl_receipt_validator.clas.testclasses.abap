*"* use this source file for your ABAP unit test classes
CLASS ltc_receipt_validator DEFINITION FINAL
FOR TESTING
RISK LEVEL HARMLESS
DURATION SHORT.

  PRIVATE SECTION.
    CONSTANTS product_id TYPE zkof6_product_id VALUE '0000000001'.
    CONSTANTS order_id TYPE zkof6_order_id VALUE '0000000001'.

    DATA cut TYPE REF TO zkof6_if_receipt_validator.

    METHODS setup.

    METHODS partial_order_passes FOR TESTING RAISING cx_static_check.
    METHODS completed_order_fails FOR TESTING RAISING cx_static_check.
    METHODS unapplied_order_fails FOR TESTING RAISING cx_static_check.
    METHODS empty_prod_input_fails FOR TESTING RAISING cx_static_check.
    METHODS check_with_prod_id_passes FOR TESTING RAISING cx_static_check.
    METHODS add_item_within_rmng_passes FOR TESTING RAISING cx_static_check.
    METHODS submit_with_items_passes FOR TESTING RAISING cx_static_check.
    METHODS submit_within_rmng_passes FOR TESTING RAISING cx_static_check.
    METHODS submit_over_rmng_fails FOR TESTING RAISING cx_static_check.
    METHODS quantity_above_rmng_fails FOR TESTING RAISING cx_static_check.
    METHODS quantity_zero_fails FOR TESTING RAISING cx_static_check.
    METHODS receipt_without_items_fails FOR TESTING RAISING cx_static_check.

    METHODS assertion_rejected_with
      IMPORTING
        error    TYPE REF TO zkof6_cx_validation
        expected TYPE symsgno.

    METHODS create_order
      RETURNING
        VALUE(result) TYPE REF TO zkof6_cl_order.

    METHODS add_item_with_quantity
      IMPORTING
        item_quantity TYPE zkof6_item_qty
        remaining     TYPE zkof6_remaining_qty
      RAISING
        cx_static_check.
ENDCLASS.

CLASS ltc_receipt_validator IMPLEMENTATION.

  METHOD setup.
    cut = NEW zkof6_cl_receipt_validator(  ).
  ENDMETHOD.

  METHOD completed_order_fails.
    DATA(order_status) = zkof6_cl_order_status=>completed.
    TRY.
        cut->validate_on_order_apply( order_status ).
        cl_abap_unit_assert=>fail( 'Expected order already completed exception' ).
      CATCH zkof6_cx_validation INTO DATA(error).
        assertion_rejected_with(
          EXPORTING
            error    = error
            expected = zkof6_cx_validation=>order_completed-msgno ).
    ENDTRY.
  ENDMETHOD.

  METHOD partial_order_passes.
    DATA(order_status) = zkof6_cl_order_status=>partial.
    cut->validate_on_order_apply( order_status ).
  ENDMETHOD.

  METHOD unapplied_order_fails.
    TRY.
        cut->validate_order_applied( VALUE #(  ) ).
        cl_abap_unit_assert=>fail( 'Expected order not applied exception' ).
      CATCH zkof6_cx_validation INTO DATA(error).
        assertion_rejected_with(
          EXPORTING
            error    = error
            expected = zkof6_cx_validation=>order_not_applied-msgno ).
    ENDTRY.
  ENDMETHOD.

  METHOD assertion_rejected_with.
    cl_abap_unit_assert=>assert_equals(
        act = error->if_t100_message~t100key-msgno
        exp = expected ).
  ENDMETHOD.

  METHOD create_order.
    result = zkof6_cl_order=>create(
                          order_id     = order_id
                          order_status = zkof6_cl_order_status=>partial
                          order_date   = '20261118'
                          items        = VALUE #(  ) ).
  ENDMETHOD.

  METHOD check_with_prod_id_passes.
    DATA(order) = create_order(  ).
    cut->validate_on_product_check(
      EXPORTING
        product_id   = product_id
        product_name = ''
        order        = order ).
  ENDMETHOD.

  METHOD empty_prod_input_fails.
    DATA(order) = create_order(  ).
    TRY.
        cut->validate_on_product_check(
          EXPORTING
            product_id   = VALUE #(  )
            product_name = ''
            order        = order ).
        cl_abap_unit_assert=>fail( 'Expected product input empty exception' ).
      CATCH zkof6_cx_validation INTO DATA(error).
        assertion_rejected_with(
        error = error
        expected = zkof6_cx_validation=>product_input_empty-msgno ).
    ENDTRY.
  ENDMETHOD.

  METHOD add_item_within_rmng_passes.
    cut->validate_on_product_add(
      EXPORTING
        product_id             = product_id
        checked_product        = VALUE zkof6_s_product( product_id = product_id )
        item_quantity          = 1
        already_added_quantity = 1
        remaining_quantity     = 2 ).
  ENDMETHOD.

  METHOD submit_with_items_passes.
    DATA(receipt) = zkof6_cl_receipt=>create(
                      order_id     = order_id
                      receipt_date = '20261118'
                      created_by   = 'TESTUSER' ).

    receipt->append_item_to_receipt(
      EXPORTING
        product_id = product_id
        quantity   = 1
        unit       = 'M' ).

    cut->validate_on_submit_before_lock(
      EXPORTING
        order   = create_order(  )
        receipt = receipt ).
  ENDMETHOD.

  METHOD submit_within_rmng_passes.
    DATA(order) = zkof6_cl_order=>create(
                    order_id     = order_id
                    order_status = zkof6_cl_order_status=>partial
                    order_date   = '20261118'
                    items        = VALUE #( ( product_id = product_id
                                              ordered_quantity = 3
                                              received_quantity = 1 ) ) ).
    DATA(receipt) = zkof6_cl_receipt=>create(
                      order_id     = order_id
                      receipt_date = '20261118'
                      created_by   = 'TESTUSER' ).

    receipt->append_item_to_receipt(
       EXPORTING
         product_id = product_id
         quantity   = 2
         unit       = 'M' ).

    cut->validate_on_submit_after_lock(
      EXPORTING
        order   = order
        receipt = receipt ).
  ENDMETHOD.

  METHOD submit_over_rmng_fails.
    DATA(order) = zkof6_cl_order=>create(
                    order_id     = order_id
                    order_status = zkof6_cl_order_status=>partial
                    order_date   = '20261118'
                    items        = VALUE #( ( product_id = product_id
                                              ordered_quantity = 3
                                              received_quantity = 1 ) ) ).
    DATA(receipt) = zkof6_cl_receipt=>create(
                      order_id     = order_id
                      receipt_date = '20261118'
                      created_by   = 'TESTUSER' ).

    receipt->append_item_to_receipt(
       EXPORTING
         product_id = product_id
         quantity   = 3
         unit       = 'M' ).
    TRY.
        cut->validate_on_submit_after_lock(
          EXPORTING
            order   = order
            receipt = receipt ).
        cl_abap_unit_assert=>fail( 'Expected quantity too big exception' ).
      CATCH zkof6_cx_validation INTO DATA(error).
        assertion_rejected_with(
        error = error
        expected = zkof6_cx_validation=>product_quantity_too_big-msgno ).
    ENDTRY.
  ENDMETHOD.

  METHOD receipt_without_items_fails.
    DATA(receipt) = zkof6_cl_receipt=>create(
                      order_id     = order_id
                      receipt_date = '20261118'
                      created_by   = 'TESTUSER' ).
    TRY.
        cut->validate_on_submit_before_lock(
          EXPORTING
            order   = create_order(  )
            receipt = receipt ).
        cl_abap_unit_assert=>fail( 'Expected no items in receipt exception' ).
      CATCH zkof6_cx_validation INTO DATA(error).
        assertion_rejected_with(
        error = error
        expected = zkof6_cx_validation=>no_items_in_receipt-msgno ).
    ENDTRY.
  ENDMETHOD.

  METHOD add_item_with_quantity.
    cut->validate_on_product_add(
        EXPORTING
          product_id             = product_id
          checked_product        = VALUE zkof6_s_product( product_id = product_id )
          item_quantity          = item_quantity
          already_added_quantity = 0
          remaining_quantity     = remaining ).
  ENDMETHOD.

  METHOD quantity_above_rmng_fails.
    TRY.
        add_item_with_quantity( item_quantity = 3 remaining = 2 ).
        cl_abap_unit_assert=>fail( 'Expected quantity too big exception' ).
      CATCH zkof6_cx_validation INTO DATA(error).
        assertion_rejected_with(
        error = error
        expected = zkof6_cx_validation=>product_quantity_too_big-msgno ).
    ENDTRY.
  ENDMETHOD.

  METHOD quantity_zero_fails.
    TRY.
        add_item_with_quantity( item_quantity = 0 remaining = 2 ).
        cl_abap_unit_assert=>fail( 'Expected quantity zero or negative exception' ).
      CATCH zkof6_cx_validation INTO DATA(error).
        assertion_rejected_with(
        error = error
        expected = zkof6_cx_validation=>product_quantity_zero_or_neg-msgno ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
