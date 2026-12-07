INTERFACE zkof6_if_orders_view
  PUBLIC .

  EVENTS items_requested
    EXPORTING VALUE(order_id) TYPE zkof6_order_id.

  METHODS set_orders
    IMPORTING
      orders TYPE zkof6_t_order_display.

  METHODS build_alv.

  METHODS close.

  METHODS show_items
    IMPORTING items TYPE zkof6_cl_order=>item_table.

  METHODS show_warning_message
    IMPORTING message TYPE string.

ENDINTERFACE.
