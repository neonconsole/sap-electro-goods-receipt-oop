CLASS zkof6_cl_transaction DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES zkof6_if_transaction .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS zkof6_cl_transaction IMPLEMENTATION.
  METHOD zkof6_if_transaction~commit.
    COMMIT WORK AND WAIT.
    IF sy-subrc <> 0.
      RAISE EXCEPTION NEW zkof6_cx_update_error( textid = zkof6_cx_update_error=>receipt_update_failed ).
    ENDIF.
  ENDMETHOD.

  METHOD zkof6_if_transaction~rollback.
    ROLLBACK WORK.
  ENDMETHOD.
ENDCLASS.
