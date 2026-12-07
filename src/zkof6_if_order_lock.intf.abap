INTERFACE zkof6_if_order_lock
  PUBLIC .

  METHODS lock
    IMPORTING
      order_id TYPE zkof6_order_id
    RAISING
      zkof6_cx_lock_failed.

  METHODS unlock
    IMPORTING
      order_id TYPE zkof6_order_id.

ENDINTERFACE.
