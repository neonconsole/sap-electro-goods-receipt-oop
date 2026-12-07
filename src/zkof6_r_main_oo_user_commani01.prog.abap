*----------------------------------------------------------------------*
***INCLUDE ZKOF6_R_MAIN_OO_USER_COMMANI01.
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0200  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_0200 INPUT.
  DATA leave_program TYPE abap_bool.
  DATA leave_to_screen_0 TYPE abap_bool.

  receipt_controller->handle_pai(
  EXPORTING
    ucomm = 0200_ucomm
  IMPORTING
    leave_to_screen_0 = leave_to_screen_0
    leave_program = leave_program
  CHANGING
    product = zkof6_s_product
    order = zkof6_s_order
    added_item_count = added_item_count ).

  CLEAR 0200_ucomm.

  IF leave_program = abap_true.
    LEAVE PROGRAM.
  ELSEIF leave_to_screen_0 = abap_true.
    LEAVE TO SCREEN 0.
  ENDIF.
ENDMODULE.
