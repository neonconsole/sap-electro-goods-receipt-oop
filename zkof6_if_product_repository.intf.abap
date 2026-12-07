INTERFACE zkof6_if_product_repository
  PUBLIC .

  TYPES:
    BEGIN OF f4_product,
      product_id   TYPE zkof6_product_id,
      product_name TYPE zkof6_product_name,
    END OF f4_product.

  TYPES f4_products TYPE STANDARD TABLE OF f4_product WITH EMPTY KEY.

  METHODS get_products_of_order
    IMPORTING
              order_id      TYPE zkof6_s_order-order_id
    RETURNING VALUE(result) TYPE f4_products.

  METHODS get_product_by_id_or_name
    IMPORTING
              search_name      TYPE zkof6_s_product-product_name
              search_id        TYPE zkof6_s_product-product_id
              applied_order_id TYPE zkof6_order_id
    RETURNING
              VALUE(result)    TYPE zkof6_s_product
    RAISING   zkof6_cx_query_no_result.

ENDINTERFACE.
