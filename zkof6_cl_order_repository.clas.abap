CLASS zkof6_cl_order_repository DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES zkof6_if_order_repository .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS zkof6_cl_order_repository IMPLEMENTATION.

  METHOD zkof6_if_order_repository~get_orders_for_report.
    SELECT oh~order_id, m~name,oh~order_date, oh~status, oh~created_by
      FROM zkof6_d_order_h AS oh
      INNER JOIN zkof6_d_manufact AS m
        ON oh~manufacturer_id = m~manufacturer_id
      WHERE
      oh~order_id IN @order_id
      AND oh~created_by IN @user
      AND oh~order_date IN @date
      AND oh~status IN @status_range
      INTO TABLE @result.
  ENDMETHOD.

  METHOD zkof6_if_order_repository~get_order_header.
    SELECT SINGLE *
    FROM zkof6_d_order_h AS oh
    WHERE oh~order_id = @order_id
    INTO @result.

    IF sy-subrc <> 0.
      RAISE EXCEPTION NEW zkof6_cx_query_no_result( textid = zkof6_cx_query_no_result=>order_not_found ).
    ENDIF.
  ENDMETHOD.

  METHOD zkof6_if_order_repository~get_order_item_quantities.
    SELECT oi~product_id, SUM( ri~quantity ) AS received_quantity, oi~ordered_quantity
    FROM zkof6_d_order_i AS oi
    LEFT OUTER JOIN zkof6_d_recp_h AS rh
    ON oi~order_id = rh~order_id
    LEFT OUTER JOIN zkof6_d_recp_i AS ri
    ON rh~receipt_id = ri~receipt_id
    AND ri~product_id = oi~product_id
    WHERE oi~order_id = @order_id
    GROUP BY oi~product_id, oi~ordered_quantity
    INTO TABLE @result.
  ENDMETHOD.
ENDCLASS.
