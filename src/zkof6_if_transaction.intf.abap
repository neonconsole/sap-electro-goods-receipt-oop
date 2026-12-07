INTERFACE zkof6_if_transaction
  PUBLIC .

  METHODS commit
    RAISING zkof6_cx_update_error.

  METHODS rollback.

ENDINTERFACE.
