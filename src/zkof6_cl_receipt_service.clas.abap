CLASS zkof6_cl_receipt_service DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES zkof6_if_receipt_service .

    METHODS constructor
      IMPORTING
        order_repository   TYPE REF TO zkof6_if_order_repository
        product_repository TYPE REF TO zkof6_if_product_repository
        receipt_repository TYPE REF TO zkof6_if_receipt_repository
        validator          TYPE REF TO zkof6_if_receipt_validator
        order_lock         TYPE REF TO zkof6_if_order_lock
        transaction        TYPE REF TO zkof6_if_transaction.
  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA order_repository TYPE REF TO zkof6_if_order_repository.
    DATA product_repository TYPE REF TO zkof6_if_product_repository.
    DATA receipt_repository TYPE REF TO zkof6_if_receipt_repository.
    DATA validator TYPE REF TO zkof6_if_receipt_validator.
    DATA order_lock TYPE REF TO zkof6_if_order_lock.
    DATA order TYPE REF TO zkof6_cl_order.
    DATA receipt TYPE REF TO zkof6_cl_receipt.
    DATA transaction TYPE REF TO zkof6_if_transaction.
    DATA checked_product TYPE zkof6_s_product.

    METHODS load_order
      IMPORTING order_id      TYPE zkof6_order_id
      RETURNING VALUE(result) TYPE REF TO zkof6_cl_order
      RAISING   zkof6_cx_error.

    METHODS clear.

ENDCLASS.


CLASS zkof6_cl_receipt_service IMPLEMENTATION.

  METHOD constructor.
    me->order_repository = order_repository.
    me->product_repository = product_repository.
    me->receipt_repository = receipt_repository.
    me->validator = validator.
    me->order_lock = order_lock.
    me->transaction = transaction.
  ENDMETHOD.

  METHOD clear.
    CLEAR: order, receipt, checked_product.
  ENDMETHOD.

  METHOD zkof6_if_receipt_service~handle_apply.
    clear(  ).
    order = load_order( order_id ).
    receipt = zkof6_cl_receipt=>create(
                order_id     = order_id
                receipt_date = sy-datum
                created_by   = sy-uname ).
    result = order->get_header_data(  ).
  ENDMETHOD.

  METHOD zkof6_if_receipt_service~handle_check.
    CLEAR checked_product.
    validator->validate_on_product_check(
      EXPORTING
        order        = order
        product_id   = product_id
        product_name = product_name
    ).
    checked_product = product_repository->get_product_by_id_or_name(
                        search_name      = product_name
                        search_id        = product_id
                        applied_order_id = order->get_order_id( ) ).
    checked_product-remaining_quantity = order->get_remaining_quantity( checked_product-product_id ).
    checked_product-received_quantity = receipt_repository->get_received_qty_by_product(
                                          order_id   = order->get_order_id(  )
                                          product_id = checked_product-product_id ).
    result = checked_product.
  ENDMETHOD.

  METHOD zkof6_if_receipt_service~handle_add_item.
    validator->validate_order_applied( order ).
    validator->validate_on_product_add(
      EXPORTING
        checked_product = checked_product
        product_id      = product_id
        item_quantity      = quantity
        already_added_quantity = receipt->get_quantity_of( checked_product-product_id )
        remaining_quantity = checked_product-remaining_quantity ).

    receipt->append_item_to_receipt(
      EXPORTING
        product_id = checked_product-product_id
        quantity   = quantity
        unit       = unit ).
    CLEAR checked_product.
    result = receipt->get_item_count(  ).
  ENDMETHOD.

  METHOD zkof6_if_receipt_service~get_products_for_f4.
    validator->validate_on_get_f4( order ).
    result = product_repository->get_products_of_order( order->get_order_id(  ) ).
  ENDMETHOD.

  METHOD zkof6_if_receipt_service~handle_submit.
    validator->validate_on_submit_before_lock(
      EXPORTING
        order   = order
        receipt = receipt ).

    DATA(order_id) = order->get_order_id(  ).

    order_lock->lock( order_id ).

    TRY.
        DATA(refreshed_order) = load_order( order_id ).

        validator->validate_on_submit_after_lock(
           EXPORTING
             order   = refreshed_order
             receipt = receipt ).

        receipt->set_receipt_id( receipt_repository->get_next_receipt_id(  ) ).

        DATA(new_order_status) = refreshed_order->calculate_order_status( receipt->get_total_added_quantity(  ) ).

        receipt_repository->post(
          EXPORTING
            receipt_items = receipt->get_receipt_items(  )
            receipt       = receipt->get_receipt_header(  )
            order_status  = new_order_status ).
        transaction->commit(  ).

      CLEANUP.
        transaction->rollback(  ).
        order_lock->unlock( order_id ).

    ENDTRY.
    order_lock->unlock( order_id ).
    clear(  ).
  ENDMETHOD.

  METHOD load_order.
    DATA(order_header) = order_repository->get_order_header( order_id ).
    validator->validate_on_order_apply( order_header-status ).
    result = zkof6_cl_order=>create(
                    order_id     = order_id
                    order_status = order_header-status
                    order_date   = order_header-order_date
                    items        = order_repository->get_order_item_quantities( order_id ) ).
  ENDMETHOD.

  METHOD zkof6_if_receipt_service~handle_exit.
    clear(  ).
  ENDMETHOD.

ENDCLASS.
