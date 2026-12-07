*"* use this source file for your ABAP unit test classes
CLASS ltc_receipt_service DEFINITION FINAL
FOR TESTING
RISK LEVEL HARMLESS
DURATION SHORT.

  PRIVATE SECTION.

    CONSTANTS order_id TYPE zkof6_order_id VALUE '0000000001'.
    CONSTANTS order_date TYPE d VALUE '20261118'.
    CONSTANTS product_id TYPE zkof6_product_id VALUE '0000000001'.

    DATA cut TYPE REF TO zkof6_if_receipt_service.
    DATA order_lock TYPE REF TO zkof6_if_order_lock.
    DATA order_repository TYPE REF TO zkof6_if_order_repository.
    DATA product_repository TYPE REF TO zkof6_if_product_repository.
    DATA receipt_repository TYPE REF TO zkof6_if_receipt_repository.
    DATA validator TYPE REF TO zkof6_if_receipt_validator.
    DATA transaction TYPE REF TO zkof6_if_transaction.
    DATA product_from_db TYPE zkof6_s_product.

    METHODS setup.

    METHODS apply_returns_order_header FOR TESTING RAISING cx_static_check.
    METHODS apply_fails_when_completed FOR TESTING RAISING cx_static_check.
    METHODS check_returns_checked_product FOR TESTING RAISING cx_static_check.
    METHODS add_item_returns_item_count FOR TESTING RAISING cx_static_check.
    METHODS submit_fails_when_locked FOR TESTING RAISING cx_static_check.
    METHODS submit_rollback_at_commit_fail FOR TESTING RAISING cx_static_check.
    METHODS submit_receipt_and_unlock FOR TESTING RAISING cx_static_check.

    METHODS apply_order
      IMPORTING
                order_id   TYPE zkof6_order_id
                order_date TYPE d
                items      TYPE zkof6_cl_order=>item_table
      RAISING   cx_static_check.
    METHODS prepare_receipt_with_item
      IMPORTING
                quantity TYPE zkof6_item_qty
      RAISING   cx_static_check.

ENDCLASS.

CLASS ltc_receipt_service IMPLEMENTATION.

  METHOD setup.

    order_lock = CAST #( cl_abap_testdouble=>create( 'zkof6_if_order_lock' ) ).
    order_repository = CAST #( cl_abap_testdouble=>create( 'zkof6_if_order_repository' ) ).
    product_repository = CAST #( cl_abap_testdouble=>create( 'zkof6_if_product_repository' ) ).
    receipt_repository = CAST #( cl_abap_testdouble=>create( 'zkof6_if_receipt_repository' ) ).
    validator = CAST #( cl_abap_testdouble=>create( 'zkof6_if_receipt_validator' ) ).
    transaction = CAST #( cl_abap_testdouble=>create( 'zkof6_if_transaction' ) ).

    product_from_db = VALUE #(
        product_id = product_id
        product_name = 'Cable'
        description = 'Cable description'
        warehouse_type = 'STANDARD'
        ordered_quantity = 10
        unit = 'M' ).

    cut = NEW zkof6_cl_receipt_service(
    order_lock = order_lock
    order_repository = order_repository
    product_repository = product_repository
    receipt_repository = receipt_repository
    validator = validator
    transaction = transaction ).

  ENDMETHOD.

  METHOD apply_returns_order_header.

    cl_abap_testdouble=>configure_call( order_repository )->returning(
        VALUE zkof6_d_order_h( order_id = order_id
        status = zkof6_cl_order_status=>new
        order_date = order_date ) ).
    order_repository->get_order_header( order_id ).

    cl_abap_testdouble=>configure_call( order_repository )->returning(
        VALUE zkof6_cl_order=>item_table( ) ).
    order_repository->get_order_item_quantities( order_id ).

    DATA(order_header) = cut->handle_apply( order_id ).

    cl_abap_unit_assert=>assert_equals(
    act = order_header-order_id
    exp = order_id ).
  ENDMETHOD.

  METHOD apply_order.
    cl_abap_testdouble=>configure_call( order_repository )->returning(
        VALUE zkof6_d_order_h( order_id = order_id
        status = zkof6_cl_order_status=>partial
        order_date = order_date ) ).
    order_repository->get_order_header( order_id ).

    cl_abap_testdouble=>configure_call( order_repository )->returning( items ).
    order_repository->get_order_item_quantities( order_id ).

    cut->handle_apply( order_id ).
  ENDMETHOD.

  METHOD check_returns_checked_product.

    apply_order(
        EXPORTING
        order_id = order_id
        order_date = order_date
        items = VALUE #( (
            product_id = product_id
            received_quantity = 4
            ordered_quantity = product_from_db-ordered_quantity ) ) ).

    cl_abap_testdouble=>configure_call( product_repository )->returning( product_from_db ).
    product_repository->get_product_by_id_or_name(
      EXPORTING
        search_name      = ''
        search_id        = product_id
        applied_order_id = order_id ).

    cl_abap_testdouble=>configure_call( receipt_repository )->returning( 4 ).
    receipt_repository->get_received_qty_by_product(
      EXPORTING
        order_id   = order_id
        product_id = product_id ).

    DATA(checked_product) = cut->handle_check( product_id   = product_id ).

    DATA(expected) = product_from_db.
    expected-remaining_quantity = 6.
    expected-received_quantity = 4.

    cl_abap_unit_assert=>assert_equals( act = checked_product exp = expected ).
  ENDMETHOD.

  METHOD apply_fails_when_completed.
    cl_abap_testdouble=>configure_call( order_repository )->returning(
        VALUE zkof6_d_order_h( order_id = order_id
        status = zkof6_cl_order_status=>completed
        order_date = order_date ) ).
    order_repository->get_order_header( order_id ).

    cl_abap_testdouble=>configure_call( validator )->raise_exception(
        NEW zkof6_cx_validation( textid = zkof6_cx_validation=>order_completed ) ).
    validator->validate_on_order_apply( order_status = zkof6_cl_order_status=>completed ).

    TRY.
        cut->handle_apply( order_id ).
        cl_abap_unit_assert=>fail( 'Expected validation exception' ).
      CATCH zkof6_cx_validation INTO DATA(error).
        cl_abap_unit_assert=>assert_equals(
        act = error->if_t100_message~t100key-msgno
        exp = zkof6_cx_validation=>order_completed-msgno ).
    ENDTRY.

  ENDMETHOD.

  METHOD submit_fails_when_locked.
    apply_order(
        EXPORTING
        order_id = order_id
        order_date = order_date
        items = VALUE #( (
            product_id = product_id
            received_quantity = 4
            ordered_quantity = 10 ) ) ).

    cl_abap_testdouble=>configure_call( order_lock )->raise_exception(
        NEW zkof6_cx_lock_failed( textid = zkof6_cx_lock_failed=>locked_by_another_user ) ).
    order_lock->lock( order_id ).

    cl_abap_testdouble=>configure_call( receipt_repository )->ignore_all_parameters(
    )->and_expect(  )->is_never_called(  ).
    receipt_repository->post(
      EXPORTING
        receipt_items = VALUE #(  )
        receipt       = VALUE #(  )
        order_status  = VALUE #(  ) ).
    TRY.
        cut->handle_submit( ).
        cl_abap_unit_assert=>fail( 'Expected order locked exception' ).
      CATCH zkof6_cx_lock_failed INTO DATA(error).
        cl_abap_unit_assert=>assert_equals(
        act = error->if_t100_message~t100key-msgno
        exp = zkof6_cx_lock_failed=>locked_by_another_user-msgno ).
    ENDTRY.
    cl_abap_testdouble=>verify_expectations( receipt_repository ).
  ENDMETHOD.

  METHOD submit_receipt_and_unlock.
    prepare_receipt_with_item( 6 ).

    cl_abap_testdouble=>configure_call( receipt_repository )->returning( '0000000001' ).
    receipt_repository->get_next_receipt_id(  ).

    cl_abap_testdouble=>configure_call( receipt_repository
    )->ignore_parameter( 'receipt_items'
    )->ignore_parameter( 'receipt'
    )->and_expect(  )->is_called_once(  ).
    receipt_repository->post(
      EXPORTING
        receipt_items = VALUE #(  )
        receipt       = VALUE #(  )
        order_status  = zkof6_cl_order_status=>completed ).

    cl_abap_testdouble=>configure_call( transaction )->and_expect(  )->is_called_once(  ).
    transaction->commit(  ).

    cl_abap_testdouble=>configure_call( transaction )->and_expect(  )->is_never_called(  ).
    transaction->rollback(  ).

    cl_abap_testdouble=>configure_call( order_lock )->and_expect(  )->is_called_once(  ).
    order_lock->lock( order_id ).

    cl_abap_testdouble=>configure_call( order_lock )->and_expect(  )->is_called_once(  ).
    order_lock->unlock( order_id ).

    cut->handle_submit(  ).

    cl_abap_testdouble=>verify_expectations( receipt_repository ).
    cl_abap_testdouble=>verify_expectations( transaction ).
    cl_abap_testdouble=>verify_expectations( order_lock ).
  ENDMETHOD.

  METHOD prepare_receipt_with_item.
    apply_order(
       EXPORTING
       order_id = order_id
       order_date = order_date
       items = VALUE #( (
           product_id = product_id
           received_quantity = 4
           ordered_quantity = 10 ) ) ).

    cl_abap_testdouble=>configure_call( product_repository )->returning( product_from_db ).
    product_repository->get_product_by_id_or_name(
      EXPORTING
        search_name      = ''
        search_id        = product_id
        applied_order_id = order_id ).

    cl_abap_testdouble=>configure_call( receipt_repository )->returning( 4 ).
    receipt_repository->get_received_qty_by_product(
      EXPORTING
        order_id   = order_id
        product_id = product_id ).

    cut->handle_check( product_id = product_id ).
    cut->handle_add_item(
      EXPORTING
        product_id = product_id
        quantity   = quantity
        unit       = product_from_db-unit ).
  ENDMETHOD.

  METHOD add_item_returns_item_count.
    prepare_receipt_with_item( 3 ).

    DATA(item_count) = cut->handle_add_item(
                         product_id = product_id
                         quantity   = 3
                         unit       = product_from_db-unit ).

    cl_abap_unit_assert=>assert_equals(
    act = item_count
    exp = 2 ).
  ENDMETHOD.

  METHOD submit_rollback_at_commit_fail.
    prepare_receipt_with_item( 6 ).

    cl_abap_testdouble=>configure_call( receipt_repository )->returning( '0000000001' ).
    receipt_repository->get_next_receipt_id(  ).

    cl_abap_testdouble=>configure_call( transaction )->raise_exception(
    NEW zkof6_cx_update_error( textid = zkof6_cx_update_error=>receipt_update_failed ) ).
    transaction->commit(  ).

    cl_abap_testdouble=>configure_call( transaction )->and_expect(  )->is_called_once(  ).
    transaction->rollback(  ).

    cl_abap_testdouble=>configure_call( order_lock )->and_expect(  )->is_called_once(  ).
    order_lock->lock( order_id ).

    cl_abap_testdouble=>configure_call( order_lock )->and_expect(  )->is_called_once(  ).
    order_lock->unlock( order_id ).

    TRY.
        cut->handle_submit(  ).
        cl_abap_unit_assert=>fail( 'Expected update exception' ).
      CATCH zkof6_cx_update_error INTO DATA(error).
        cl_abap_unit_assert=>assert_equals(
        act = error->if_t100_message~t100key-msgno
        exp = zkof6_cx_update_error=>receipt_update_failed-msgno ).
    ENDTRY.
    cl_abap_testdouble=>verify_expectations( transaction ).
    cl_abap_testdouble=>verify_expectations( order_lock ).
  ENDMETHOD.

ENDCLASS.
