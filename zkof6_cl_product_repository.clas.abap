CLASS zkof6_cl_product_repository DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES zkof6_if_product_repository .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS zkof6_cl_product_repository IMPLEMENTATION.

  METHOD zkof6_if_product_repository~get_products_of_order.
    SELECT p~product_id, pt~product_name
    FROM zkof6_d_order_i AS oi
    INNER JOIN zkof6_d_product AS p
    ON oi~product_id = p~product_id
    INNER JOIN zkof6_d_prod_t AS pt
    ON p~product_id = pt~product_id
    WHERE oi~order_id = @order_id AND pt~langu = @sy-langu
    INTO CORRESPONDING FIELDS OF TABLE @result.
  ENDMETHOD.

  METHOD zkof6_if_product_repository~get_product_by_id_or_name.
    SELECT SINGLE
    oi~product_id,
    oi~ordered_quantity,
    p~unit,
    p~warehouse_type,
    pt~product_name,
    pt~description
    FROM zkof6_d_order_i AS oi
    INNER JOIN zkof6_d_product AS p
      ON oi~product_id = p~product_id
    INNER JOIN zkof6_d_prod_t AS pt
      ON oi~product_id = pt~product_id
    WHERE ( ( @search_id IS NOT INITIAL AND oi~product_id = @search_id )
          OR ( @search_name IS NOT INITIAL AND pt~product_name = @search_name ) )
    AND oi~order_id = @applied_order_id
    AND pt~langu = @sy-langu
    INTO CORRESPONDING FIELDS OF @result.

    IF sy-subrc <> 0.
      RAISE EXCEPTION NEW zkof6_cx_query_no_result( textid = zkof6_cx_query_no_result=>product_not_found_in_order ).
    ENDIF.
  ENDMETHOD.

ENDCLASS.
