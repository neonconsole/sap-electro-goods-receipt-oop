CLASS zkof6_cl_receipt_controller DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE .

  PUBLIC SECTION.

    CLASS-METHODS create
      RETURNING VALUE(result) TYPE REF TO zkof6_cl_receipt_controller.

    METHODS handle_pai
      IMPORTING
        ucomm                    TYPE sy-ucomm
      EXPORTING
        VALUE(leave_to_screen_0) TYPE abap_bool
        VALUE(leave_program)     TYPE abap_bool
      CHANGING
        product                  TYPE zkof6_s_product
        order                    TYPE zkof6_s_order
        added_item_count         TYPE i.

    METHODS handle_f4_product.

  PROTECTED SECTION.
  PRIVATE SECTION.
    CONSTANTS back TYPE sy-ucomm VALUE 'BACK' ##NO_TEXT.
    CONSTANTS cancel TYPE sy-ucomm VALUE 'CANCEL' ##NO_TEXT.
    CONSTANTS exit TYPE sy-ucomm VALUE 'EXIT' ##NO_TEXT.
    CONSTANTS apply_order TYPE sy-ucomm VALUE 'APPLYO' ##NO_TEXT.
    CONSTANTS check_item TYPE sy-ucomm VALUE 'CHECKI' ##NO_TEXT.
    CONSTANTS add_item TYPE sy-ucomm VALUE 'ADDI' ##NO_TEXT.
    CONSTANTS submit_receipt TYPE sy-ucomm VALUE 'SUBMIT' ##NO_TEXT.

    DATA service TYPE REF TO zkof6_if_receipt_service.
    DATA view TYPE REF TO zkof6_if_receipt_view.

    METHODS constructor
      IMPORTING
        service TYPE REF TO zkof6_if_receipt_service
        view    TYPE REF TO zkof6_if_receipt_view.

ENDCLASS.


CLASS zkof6_cl_receipt_controller IMPLEMENTATION.
  METHOD handle_pai.
    TRY.
        CASE ucomm.
          WHEN back OR cancel.
            service->handle_exit(  ).
            view->clear_screen(
              CHANGING
                order            = order
                product          = product
                added_item_count = added_item_count ).
            leave_to_screen_0 = abap_true.

          WHEN exit.
            service->handle_exit(  ).
            view->clear_screen(
              CHANGING
                order            = order
                product          = product
                added_item_count = added_item_count ).
            leave_program = abap_true.

          WHEN apply_order.
            view->clear_screen_product(
              CHANGING
                product = product ).
            view->show_item_count(
              EXPORTING
                item_count       = 0
              CHANGING
                added_item_count = added_item_count ).

            DATA(order_data) = service->handle_apply( order-order_id ).
            view->show_order( EXPORTING order_data = order_data CHANGING order = order ).

          WHEN check_item.
            DATA(checked_product) = service->handle_check(
              EXPORTING
                product_id   = product-product_id
                product_name = product-product_name ).
            view->show_product( EXPORTING product_data = checked_product CHANGING product = product ).
            MESSAGE s004(zkof6_ew_msg) INTO DATA(check_item_message).
            view->show_message(
              EXPORTING
                message      = check_item_message
                message_type = 'S').

          WHEN add_item.
            DATA(item_count) = service->handle_add_item(
                                 product_id = product-product_id
                                 quantity   = product-item_quantity
                                 unit       = product-unit ).
            view->show_item_count(
              EXPORTING
                item_count       = item_count
              CHANGING
                added_item_count = added_item_count ).
            view->clear_screen_product(
              CHANGING
                product = product ).

            MESSAGE s008(zkof6_ew_msg) INTO DATA(add_item_message).
            view->show_message(
              EXPORTING
                message      = add_item_message
                message_type = 'S').

          WHEN submit_receipt.
            service->handle_submit(  ).
            view->clear_screen(
              CHANGING
                order            = order
                product          = product
                added_item_count = added_item_count ).

            MESSAGE s014(zkof6_ew_msg) INTO DATA(submit_message).
            view->show_message(
              EXPORTING
                message      = submit_message
                message_type = 'S').
        ENDCASE.

      CATCH zkof6_cx_error INTO DATA(error).
        view->show_error( error ).
    ENDTRY.
  ENDMETHOD.

  METHOD create.
    DATA(order_repository) = NEW zkof6_cl_order_repository(  ).
    DATA(product_repository) = NEW zkof6_cl_product_repository(  ).
    DATA(receipt_view) = NEW zkof6_cl_receipt_view(  ).
    DATA(receipt_repository) = NEW zkof6_cl_receipt_repository(  ).
    DATA(validator) = NEW zkof6_cl_receipt_validator(  ).
    DATA(order_lock) = NEW zkof6_cl_order_lock(  ).
    DATA(transaction) = NEW zkof6_cl_transaction(  ).
    DATA(receipt_service) = NEW zkof6_cl_receipt_service(
                                order_repository = order_repository
                                product_repository = product_repository
                                receipt_repository = receipt_repository
                                validator = validator
                                order_lock = order_lock
                                transaction = transaction ).

    result = NEW #( service = receipt_service
                    view = receipt_view ).
  ENDMETHOD.

  METHOD constructor.
    me->service = service.
    me->view = view.
  ENDMETHOD.

  METHOD handle_f4_product.
    TRY.
        view->show_product_f4( products = service->get_products_for_f4( ) ).
      CATCH zkof6_cx_error INTO DATA(error).
        view->show_error( error ).
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
