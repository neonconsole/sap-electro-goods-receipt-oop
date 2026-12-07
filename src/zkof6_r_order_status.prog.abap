*&---------------------------------------------------------------------*
*& Report zkof6_r_order_status
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zkof6_r_order_status.

TABLES sscrfields.

CONSTANTS back TYPE sy-ucomm VALUE 'BACK'.

DATA order_id TYPE zkof6_d_order_h-order_id.
DATA user TYPE zkof6_d_order_h-created_by.
DATA date TYPE zkof6_d_order_h-order_date.

SELECTION-SCREEN PUSHBUTTON 1(20) TEXT-t03 USER-COMMAND back VISIBLE LENGTH 20.
SELECTION-SCREEN SKIP.
SELECTION-SCREEN BEGIN OF BLOCK b01 WITH FRAME TITLE TEXT-t01.

  SELECTION-SCREEN BEGIN OF BLOCK b02 WITH FRAME TITLE TEXT-t02.
    PARAMETERS:
      p_ex_com AS CHECKBOX USER-COMMAND exclude,
      p_ex_par AS CHECKBOX USER-COMMAND exclude,
      p_ex_new AS CHECKBOX USER-COMMAND exclude.
  SELECTION-SCREEN END OF BLOCK b02.
  PARAMETERS:
  p_addflt AS CHECKBOX USER-COMMAND toggle_filters.

  SELECT-OPTIONS:
  s_ord_id FOR order_id MODIF ID gr1,
  s_user FOR user MODIF ID gr1,
  s_date FOR date MODIF ID gr1.


SELECTION-SCREEN END OF BLOCK b01.

AT SELECTION-SCREEN.

  IF sscrfields-ucomm = back.
    LEAVE TO TRANSACTION 'ZKOF6_RECEIVE_ORD_OO'.
  ENDIF.

  IF p_ex_com = abap_true AND p_ex_par = abap_true AND p_ex_new = abap_true.
    MESSAGE e023(zkof6_ew_msg).
  ENDIF.

AT SELECTION-SCREEN OUTPUT.
  LOOP AT SCREEN.
    IF screen-group1 = 'GR1' AND p_addflt = abap_true.
      screen-active = '1'.
      MODIFY SCREEN.
    ELSEIF screen-group1 = 'GR1' AND p_addflt = abap_false.
      screen-active = '0'.
      MODIFY SCREEN.
    ENDIF.
  ENDLOOP.

START-OF-SELECTION.
  DATA(controller) = zkof6_cl_order_controller=>create( ) .
  DATA(orders_found) = controller->run(
    EXPORTING
      exclude_completed = p_ex_com
      exclude_partial   = p_ex_par
      exclude_new       = p_ex_new
      order_id_range    = s_ord_id[]
      user_range        = s_user[]
      date_range        = s_date[]
  ).

  IF orders_found = abap_true.
    CALL SCREEN 1100.
  ENDIF.

  INCLUDE zkof6_r_order_status_statuso01.

  INCLUDE zkof6_r_order_status_user_ci01.
