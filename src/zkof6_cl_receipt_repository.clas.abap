CLASS zkof6_cl_receipt_repository DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES zkof6_if_receipt_repository .
  PROTECTED SECTION.
  PRIVATE SECTION.
    CONSTANTS receipt_number_range TYPE nrnr VALUE '01'.
    CONSTANTS receipt_number_object TYPE nrobj VALUE 'ZKOF6_REC'.
ENDCLASS.


CLASS zkof6_cl_receipt_repository IMPLEMENTATION.

  METHOD zkof6_if_receipt_repository~get_received_qty_by_product.
    SELECT SINGLE SUM( ri~quantity )
    FROM zkof6_d_recp_i AS ri
    INNER JOIN zkof6_d_recp_h AS rh
    ON ri~receipt_id = rh~receipt_id
    WHERE rh~order_id = @order_id AND ri~product_id = @product_id
    INTO @result.
  ENDMETHOD.

  METHOD zkof6_if_receipt_repository~get_next_receipt_id.

    CALL FUNCTION 'NUMBER_GET_NEXT'
      EXPORTING
        nr_range_nr        = receipt_number_range
        object             = receipt_number_object
      IMPORTING
        number             = result
      EXCEPTIONS
        interval_not_found = 1
        interval_overflow  = 2
        OTHERS             = 3.

    CASE sy-subrc.
      WHEN 1.
        RAISE EXCEPTION NEW zkof6_cx_receipt_id_failed( textid = zkof6_cx_receipt_id_failed=>interval_not_found ).
      WHEN 2.
        RAISE EXCEPTION NEW zkof6_cx_receipt_id_failed( textid = zkof6_cx_receipt_id_failed=>interval_overflow ).
      WHEN 3.
        RAISE EXCEPTION NEW zkof6_cx_receipt_id_failed( textid = zkof6_cx_receipt_id_failed=>other_error ).
    ENDCASE.
  ENDMETHOD.

  METHOD zkof6_if_receipt_repository~post.
    CALL FUNCTION 'ZKOF6_POST_RECEIPT' IN UPDATE TASK
      EXPORTING
        it_receipt_items = receipt_items
        is_receipt       = receipt
        iv_order_status  = order_status.
  ENDMETHOD.

ENDCLASS.
