CLASS zkof6_cl_maintenance_view DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS call
      IMPORTING view_name TYPE tabname
      RAISING   zkof6_cx_error.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.

CLASS zkof6_cl_maintenance_view IMPLEMENTATION.
  METHOD call.
    CALL FUNCTION 'VIEW_MAINTENANCE_CALL'
      EXPORTING
        action    = 'U'
        view_name = view_name
      EXCEPTIONS
        OTHERS    = 1.
    IF sy-subrc <> 0.
      RAISE EXCEPTION NEW zkof6_cx_maintenance_error( textid = zkof6_cx_maintenance_error=>error_calling_maintenance ).
    ENDIF.
  ENDMETHOD.

ENDCLASS.
