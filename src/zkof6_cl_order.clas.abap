CLASS zkof6_cl_order DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE .

  PUBLIC SECTION.
    TYPES:
      BEGIN OF item,
        product_id        TYPE zkof6_product_id,
        received_quantity TYPE zkof6_received_qty,
        ordered_quantity  TYPE zkof6_ordered_qty,
      END OF item.

    TYPES:
      item_table TYPE STANDARD TABLE OF item WITH KEY product_id.

    CLASS-METHODS create
      IMPORTING
                order_id      TYPE zkof6_order_id
                order_status  TYPE zkof6_order_status
                order_date    TYPE zkof6_order_date
                items         TYPE item_table
      RETURNING VALUE(result) TYPE REF TO zkof6_cl_order.

    METHODS get_remaining_quantity
      IMPORTING
        product_id    TYPE zkof6_product_id
      RETURNING
        VALUE(result) TYPE zkof6_item_qty.

    METHODS get_order_id
      RETURNING VALUE(result) TYPE zkof6_order_id.

    METHODS get_header_data
      RETURNING VALUE(result) TYPE zkof6_s_order.

    METHODS get_total_remaining_quantity
      RETURNING VALUE(result) TYPE zkof6_item_qty.

    METHODS calculate_order_status
      IMPORTING
                total_added_quantity TYPE zkof6_item_qty
      RETURNING VALUE(result)        TYPE zkof6_order_status.

  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA order_id TYPE zkof6_order_id.
    DATA order_status TYPE zkof6_order_status.
    DATA order_date TYPE zkof6_order_date.
    DATA items TYPE item_table.

    METHODS constructor
      IMPORTING
        order_id     TYPE zkof6_order_id
        order_status TYPE zkof6_order_status
        order_date   TYPE zkof6_order_date
        items        TYPE item_table.
ENDCLASS.


CLASS zkof6_cl_order IMPLEMENTATION.

  METHOD create.
    result = NEW #(
    order_id = order_id
    order_status = order_status
    order_date = order_date
    items = items ).
  ENDMETHOD.

  METHOD constructor.
    me->order_id = order_id.
    me->order_status = order_status.
    me->order_date = order_date.
    me->items = items.
  ENDMETHOD.

  METHOD get_remaining_quantity.
    DATA(order_item) = VALUE #( items[ product_id = product_id ] OPTIONAL ).
    result = order_item-ordered_quantity - order_item-received_quantity.
  ENDMETHOD.

  METHOD get_order_id.
    result = me->order_id.
  ENDMETHOD.

  METHOD get_header_data.
    result = VALUE #( order_id = order_id
                      status = order_status
                      order_date = order_date ).
  ENDMETHOD.

  METHOD get_total_remaining_quantity.
    LOOP AT items INTO DATA(item).
      result = result + get_remaining_quantity( item-product_id ).
    ENDLOOP.
  ENDMETHOD.

  METHOD calculate_order_status.
    IF get_total_remaining_quantity(  ) = total_added_quantity.
      result = zkof6_cl_order_status=>completed.
    ELSE.
      result = zkof6_cl_order_status=>partial.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
