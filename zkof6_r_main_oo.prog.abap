*&---------------------------------------------------------------------*
*& Report ZKOF6_R_MAIN_OO
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zkof6_r_main_oo.

TABLES  sscrfields.
TABLES  zkof6_s_order.
TABLES  zkof6_s_product.

CONSTANTS receive_order TYPE sy-ucomm VALUE 'RECV'.
CONSTANTS show_orders TYPE sy-ucomm VALUE 'STAT'.
CONSTANTS admin_view TYPE sy-ucomm VALUE 'ADM'.
CONSTANTS edit_orders TYPE sy-ucomm VALUE 'ORDER'.
CONSTANTS edit_order_items TYPE sy-ucomm VALUE 'ORDER_I'.
CONSTANTS edit_products TYPE sy-ucomm VALUE 'PROD'.
CONSTANTS edit_manufacturers TYPE sy-ucomm VALUE 'MANU'.
CONSTANTS back TYPE sy-ucomm VALUE 'BACK'.

DATA  0200_ucomm           TYPE sy-ucomm.
DATA  added_item_count     TYPE i.
DATA  receipt_controller   TYPE REF TO zkof6_cl_receipt_controller.
DATA  maintenance          TYPE REF TO zkof6_cl_maintenance_view.

SELECTION-SCREEN BEGIN OF BLOCK b01 WITH FRAME TITLE TEXT-t04.
  SELECTION-SCREEN SKIP.
  SELECTION-SCREEN PUSHBUTTON /1(20) TEXT-t01 USER-COMMAND recv VISIBLE LENGTH 20.
  SELECTION-SCREEN SKIP.
  SELECTION-SCREEN PUSHBUTTON /1(20) TEXT-t02 USER-COMMAND stat VISIBLE LENGTH 20.
  SELECTION-SCREEN SKIP.
  SELECTION-SCREEN PUSHBUTTON /1(20) TEXT-t03 USER-COMMAND adm VISIBLE LENGTH 20.
  SELECTION-SCREEN SKIP.
SELECTION-SCREEN END OF BLOCK b01.

SELECTION-SCREEN BEGIN OF SCREEN 0300.
  SELECTION-SCREEN BEGIN OF BLOCK b02 WITH FRAME TITLE TEXT-t05.
    SELECTION-SCREEN SKIP.
    SELECTION-SCREEN PUSHBUTTON /1(20) TEXT-t06 USER-COMMAND order VISIBLE LENGTH 20.
    SELECTION-SCREEN SKIP.
    SELECTION-SCREEN PUSHBUTTON /1(20) TEXT-t07 USER-COMMAND order_i VISIBLE LENGTH 20.
    SELECTION-SCREEN SKIP.
    SELECTION-SCREEN PUSHBUTTON /1(20) TEXT-t08 USER-COMMAND prod VISIBLE LENGTH 20.
    SELECTION-SCREEN SKIP.
    SELECTION-SCREEN PUSHBUTTON /1(20) TEXT-t09 USER-COMMAND manu VISIBLE LENGTH 20.
    SELECTION-SCREEN SKIP.
    SELECTION-SCREEN PUSHBUTTON /1(20) TEXT-t10 USER-COMMAND back VISIBLE LENGTH 20.
    SELECTION-SCREEN SKIP.
  SELECTION-SCREEN END OF BLOCK b02.
SELECTION-SCREEN END OF SCREEN 0300.

INITIALIZATION.

  receipt_controller = zkof6_cl_receipt_controller=>create(  ).
  maintenance = NEW zkof6_cl_maintenance_view(  ).

AT SELECTION-SCREEN.

  CASE sy-dynnr.
    WHEN '1000'.
      CASE sscrfields-ucomm.
        WHEN receive_order.
          CALL SCREEN 0200.
        WHEN show_orders.
          SUBMIT zkof6_r_order_status VIA SELECTION-SCREEN AND RETURN.
        WHEN admin_view.
          CALL SELECTION-SCREEN 0300.
      ENDCASE.

    WHEN '0300'.
      TRY.
          CASE sscrfields-ucomm.
            WHEN edit_orders.
              maintenance->call( 'ZKOF6_D_ORDER_H' ).

            WHEN edit_order_items.
              maintenance->call( 'ZKOF6_D_ORDER_I' ).

            WHEN edit_products.
              maintenance->call( 'ZKOF6_V_PRODUCT' ).

            WHEN edit_manufacturers.
              maintenance->call( 'ZKOF6_D_MANUFACT' ).

            WHEN back.
              LEAVE TO SCREEN 0.
          ENDCASE.
        CATCH zkof6_cx_error INTO DATA(error).
          MESSAGE error TYPE 'S' DISPLAY LIKE 'E'.
      ENDTRY.
  ENDCASE.

  INCLUDE zkof6_r_main_oo_status_0200o01.

  INCLUDE zkof6_r_main_oo_user_commani01.

MODULE f4_product INPUT.
  receipt_controller->handle_f4_product(  ).
ENDMODULE.
