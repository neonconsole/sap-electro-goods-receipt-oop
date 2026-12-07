CLASS zkof6_cl_receipt_view DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES zkof6_if_receipt_view .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS zkof6_cl_receipt_view IMPLEMENTATION.

  METHOD zkof6_if_receipt_view~show_item_count.
    added_item_count = item_count.
  ENDMETHOD.

  METHOD zkof6_if_receipt_view~show_order.
    order = order_data.
  ENDMETHOD.

  METHOD zkof6_if_receipt_view~show_product.
    product = product_data.
  ENDMETHOD.

  METHOD zkof6_if_receipt_view~show_product_f4.
    DATA return_tab TYPE STANDARD TABLE OF ddshretval.
    DATA(products_copy) = products.

    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        retfield        = 'product_name'
        dynpprog        = sy-cprog
        dynpnr          = sy-dynnr
        dynprofield     = 'ZKOF6_S_PRODUCT-PRODUCT_NAME'
        value_org       = 'S'
      TABLES
        value_tab       = products_copy
        return_tab      = return_tab
      EXCEPTIONS
        parameter_error = 1
        no_values_found = 2
        OTHERS          = 3.

    IF sy-subrc = 1 OR sy-subrc = 3.
      RAISE EXCEPTION NEW zkof6_cx_f4_error( textid = zkof6_cx_f4_error=>other_error ).
    ENDIF.

    IF sy-subrc = 2.
      RAISE EXCEPTION NEW zkof6_cx_f4_error( textid = zkof6_cx_f4_error=>no_products ).
    ENDIF.
  ENDMETHOD.

  METHOD zkof6_if_receipt_view~clear_screen.
    CLEAR: order, product, added_item_count.
  ENDMETHOD.

  METHOD zkof6_if_receipt_view~clear_screen_product.
    CLEAR product.
  ENDMETHOD.

  METHOD zkof6_if_receipt_view~show_message.
    MESSAGE message TYPE message_type.
  ENDMETHOD.

  METHOD zkof6_if_receipt_view~show_error.
    MESSAGE error TYPE 'S' DISPLAY LIKE 'E'.
  ENDMETHOD.

ENDCLASS.
