CLASS zkof6_cl_receipt DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE .

  PUBLIC SECTION.
    CLASS-METHODS create
      IMPORTING
                order_id      TYPE zkof6_order_id
                receipt_date  TYPE d
                created_by    TYPE syuname
      RETURNING VALUE(result) TYPE REF TO zkof6_cl_receipt.

    METHODS set_receipt_id
      IMPORTING
        receipt_id TYPE zkof6_receipt_id.

    METHODS append_item_to_receipt
      IMPORTING
        product_id TYPE zkof6_product_id
        quantity   TYPE zkof6_item_qty
        unit       TYPE zkof6_unit.

    METHODS get_item_count
      RETURNING VALUE(result) TYPE i.

    METHODS get_quantity_of
      IMPORTING
                product_id    TYPE zkof6_product_id
      RETURNING VALUE(result) TYPE zkof6_item_qty.

    METHODS get_receipt_items
      RETURNING VALUE(result) TYPE zkof6_t_recp_i.

    METHODS get_total_added_quantity
      RETURNING VALUE(result) TYPE zkof6_item_qty.

    METHODS get_receipt_header
      RETURNING VALUE(result) TYPE zkof6_d_recp_h.

  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA receipt_header TYPE zkof6_d_recp_h.
    DATA receipt_items TYPE zkof6_t_recp_i.
    DATA item_number TYPE i.

    METHODS constructor
      IMPORTING
        order_id     TYPE zkof6_order_id
        receipt_date TYPE d
        created_by   TYPE syuname.

    METHODS get_next_item_number
      RETURNING VALUE(result) TYPE i.

ENDCLASS.


CLASS zkof6_cl_receipt IMPLEMENTATION.

  METHOD constructor.
    me->receipt_header-order_id = order_id.
    me->receipt_header-receipt_date = receipt_date.
    me->receipt_header-created_by = created_by.
  ENDMETHOD.

  METHOD set_receipt_id.
    receipt_header-receipt_id = receipt_id.
    LOOP AT receipt_items ASSIGNING FIELD-SYMBOL(<fs_item>).
      <fs_item>-receipt_id = receipt_id.
    ENDLOOP.
  ENDMETHOD.

  METHOD append_item_to_receipt.
    APPEND VALUE zkof6_d_recp_i(
                            receipt_id = receipt_header-receipt_id
                            product_id = product_id
                            unit = unit
                            quantity = quantity
                            item_no = get_next_item_number(  )
     ) TO receipt_items.
  ENDMETHOD.

  METHOD get_next_item_number.
    item_number = item_number + 10.
    result = item_number.
  ENDMETHOD.

  METHOD get_item_count.
    result = lines( receipt_items ).
  ENDMETHOD.

  METHOD get_quantity_of.
    LOOP AT receipt_items INTO DATA(item) WHERE product_id = product_id.
      result = result + item-quantity.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_receipt_items.
    result = receipt_items.
  ENDMETHOD.

  METHOD get_total_added_quantity.
    LOOP AT receipt_items INTO DATA(item).
      result = result + item-quantity.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_receipt_header.
    result = receipt_header.
  ENDMETHOD.

  METHOD create.
    result = NEW #(
    order_id = order_id
    receipt_date = receipt_date
    created_by = created_by ).
  ENDMETHOD.

ENDCLASS.
