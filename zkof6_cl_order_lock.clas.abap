CLASS zkof6_cl_order_lock DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES zkof6_if_order_lock .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS zkof6_cl_order_lock IMPLEMENTATION.

  METHOD zkof6_if_order_lock~lock.
    CALL FUNCTION 'ENQUEUE_EZKOF6_ORDER'
      EXPORTING
        mode_zkof6_d_order_h = 'E'
        mandt                = sy-mandt
        order_id             = order_id
        _scope               = '2'
      EXCEPTIONS
        foreign_lock         = 1
        system_failure       = 2
        OTHERS               = 3.
    CASE sy-subrc.
      WHEN 0.
        RETURN.
      WHEN 1.
        RAISE EXCEPTION NEW zkof6_cx_lock_failed( textid = zkof6_cx_lock_failed=>locked_by_another_user ).
      WHEN 2 OR 3.
        RAISE EXCEPTION NEW zkof6_cx_lock_failed( textid = zkof6_cx_lock_failed=>technical_error ).
    ENDCASE.
  ENDMETHOD.

  METHOD zkof6_if_order_lock~unlock.
    CALL FUNCTION 'DEQUEUE_EZKOF6_ORDER'
      EXPORTING
        mode_zkof6_d_order_h = 'E'
        mandt                = sy-mandt
        order_id             = order_id
        _scope               = '2'.
  ENDMETHOD.
ENDCLASS.
