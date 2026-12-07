*"* use this source file for your ABAP unit test classes

CLASS ltc_order DEFINITION FINAL
FOR TESTING
RISK LEVEL HARMLESS
DURATION SHORT.

  PRIVATE SECTION.

    CONSTANTS product_a TYPE zkof6_product_id VALUE '0000000001'.
    CONSTANTS product_b TYPE zkof6_product_id VALUE '0000000002'.

    METHODS setup.

    METHODS remaining_is_ord_minus_recvd FOR TESTING.
    METHODS total_remaining_sums_all_items FOR TESTING.
    METHODS status_completed_when_all_add FOR TESTING.
    METHODS status_partial_when_some_added FOR TESTING.

    DATA cut TYPE REF TO zkof6_cl_order.

ENDCLASS.

CLASS ltc_order IMPLEMENTATION.

  METHOD setup.
    cut = zkof6_cl_order=>create(
            order_id     =  '0000000001'
            order_status =  zkof6_cl_order_status=>partial
            order_date   =  '20261118'
            items        = VALUE #(
            ( product_id = product_a
            ordered_quantity = 10
            received_quantity = 4 )
            ( product_id = product_b
            ordered_quantity = 10
            received_quantity = 0 ) ) ).
  ENDMETHOD.

  METHOD remaining_is_ord_minus_recvd.
    cl_abap_unit_assert=>assert_equals(
      EXPORTING
        act                  = cut->get_remaining_quantity( product_a )
        exp                  = 6 ).
  ENDMETHOD.

  METHOD total_remaining_sums_all_items.
    cl_abap_unit_assert=>assert_equals(
      EXPORTING
        act                  = cut->get_total_remaining_quantity(  )
        exp                  = 16 ).
  ENDMETHOD.

  METHOD status_completed_when_all_add.
    cl_abap_unit_assert=>assert_equals(
      EXPORTING
        act                  = cut->calculate_order_status( 16 )
        exp                  = zkof6_cl_order_status=>completed ).
  ENDMETHOD.

  METHOD status_partial_when_some_added.
    cl_abap_unit_assert=>assert_equals(
      EXPORTING
        act                  = cut->calculate_order_status( 15 )
        exp                  = zkof6_cl_order_status=>partial ).
  ENDMETHOD.

ENDCLASS.
