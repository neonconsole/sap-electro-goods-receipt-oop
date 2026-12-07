CLASS zkof6_cx_query_no_result DEFINITION
  PUBLIC
  INHERITING FROM zkof6_cx_error
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CONSTANTS:
      BEGIN OF order_not_found,
        msgid TYPE symsgid VALUE 'ZKOF6_EW_MSG',
        msgno TYPE symsgno VALUE '001',
        attr1 TYPE scx_attrname VALUE '',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF order_not_found,
      BEGIN OF product_not_found_in_order,
      msgid TYPE symsgid VALUE 'ZKOF6_EW_MSG',
      msgno TYPE symsgno VALUE '003',
      attr1 TYPE scx_attrname VALUE '',
      attr2 TYPE scx_attrname VALUE '',
      attr3 TYPE scx_attrname VALUE '',
      attr4 TYPE scx_attrname VALUE '',
      END OF product_not_found_in_order.
    METHODS constructor
      IMPORTING
        !textid   LIKE if_t100_message=>t100key OPTIONAL
        !previous LIKE previous OPTIONAL .
PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS zkof6_cx_query_no_result IMPLEMENTATION.

  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    CALL METHOD super->constructor
      EXPORTING
        previous = previous.
    CLEAR me->textid.
    IF textid IS INITIAL.
      if_t100_message~t100key = if_t100_message=>default_textid.
    ELSE.
      if_t100_message~t100key = textid.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
