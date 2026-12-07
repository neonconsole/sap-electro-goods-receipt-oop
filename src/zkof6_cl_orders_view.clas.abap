CLASS zkof6_cl_orders_view DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES zkof6_if_orders_view .
  PROTECTED SECTION.
  PRIVATE SECTION.
    TYPES BEGIN OF order_for_display.
    INCLUDE TYPE zkof6_s_order_display.
    TYPES color TYPE lvc_t_scol.
    TYPES END OF order_for_display.

    CONSTANTS show_items_function TYPE salv_de_function VALUE 'SHOW_ITEMS'.

    DATA salv TYPE REF TO cl_salv_table.
    DATA container TYPE REF TO cl_gui_custom_container.
    DATA orders_for_display TYPE TABLE OF order_for_display.

    METHODS configure_toolbar
      RAISING cx_salv_error.

    METHODS configure_layout.

    METHODS configure_columns
      RAISING
        cx_salv_data_error.

    METHODS configure_sorting
      RAISING
        cx_salv_not_found
        cx_salv_existing
        cx_salv_data_error.

    METHODS configure_selection.

    METHODS register_events.

    METHODS request_items
      IMPORTING row TYPE i.

    METHODS on_double_click
      FOR EVENT double_click OF cl_salv_events_table
      IMPORTING row.

    METHODS on_added_function
      FOR EVENT added_function OF cl_salv_events_table
      IMPORTING e_salv_function.

    METHODS set_status_color.
ENDCLASS.


CLASS zkof6_cl_orders_view IMPLEMENTATION.

  METHOD zkof6_if_orders_view~set_orders.
    orders_for_display = CORRESPONDING #( orders ).
    set_status_color(  ).
  ENDMETHOD.

  METHOD configure_toolbar.
    DATA(functions) = salv->get_functions(  ).
    functions->set_all( abap_true ).
    functions->add_function(
      EXPORTING
        name     = show_items_function
        text     = CONV #( 'Show items'(001) )
        tooltip  = CONV #( 'Show items of selected order'(002) )
        position = if_salv_c_function_position=>right_of_salv_functions ).
  ENDMETHOD.

  METHOD configure_layout.
    salv->get_display_settings(  )->set_striped_pattern( abap_false ).
    DATA(layout) = salv->get_layout(  ).
    layout->set_key( VALUE #( report = sy-cprog ) ).
    layout->set_save_restriction( if_salv_c_layout=>restrict_none ).
  ENDMETHOD.

  METHOD zkof6_if_orders_view~build_alv.
    IF salv IS BOUND.
      RETURN.
    ENDIF.

    container = NEW #( container_name = 'ORDERS_CONTAINER' ).

    TRY.
        cl_salv_table=>factory(
          EXPORTING r_container = container
          IMPORTING r_salv_table = salv
          CHANGING t_table = orders_for_display ).
        configure_toolbar(  ).
        configure_layout(  ).
        configure_columns(  ).
        configure_sorting(  ).
        configure_selection(  ).
        register_events(  ).
        salv->display( ).

      CATCH cx_salv_error INTO DATA(error).
        MESSAGE error TYPE 'S' DISPLAY LIKE 'E'.
    ENDTRY.
  ENDMETHOD.

  METHOD zkof6_if_orders_view~close.
    IF container IS BOUND.
      container->free(  ).
    ENDIF.
    CLEAR: salv, container.
  ENDMETHOD.

  METHOD configure_columns.
    DATA(columns) = salv->get_columns(  ).
    columns->set_optimize( abap_true ).
    columns->set_color_column( 'COLOR' ).
  ENDMETHOD.

  METHOD configure_sorting.
    salv->get_sorts(  )->add_sort(
      EXPORTING
        columnname = 'ORDER_DATE'
        sequence   = if_salv_c_sort=>sort_down
        group      = if_salv_c_sort=>group_none
        obligatory = if_salv_c_bool_sap=>false ).
  ENDMETHOD.

  METHOD configure_selection.
    salv->get_selections(  )->set_selection_mode( if_salv_c_selection_mode=>single ).
  ENDMETHOD.

  METHOD register_events.
    DATA(events) = salv->get_event(  ).
    SET HANDLER on_double_click FOR events.
    SET HANDLER on_added_function FOR events.
  ENDMETHOD.

  METHOD on_double_click.
    request_items( row ).
  ENDMETHOD.

  METHOD on_added_function.
    IF e_salv_function <> show_items_function.
      RETURN.
    ENDIF.
    DATA(selected_rows) = salv->get_selections(  )->get_selected_rows(  ).
    IF lines( selected_rows ) = 1.
      request_items( selected_rows[ 1 ] ).
    ELSE.
      MESSAGE s024(zkof6_ew_msg) DISPLAY LIKE 'E'.
    ENDIF.
  ENDMETHOD.

  METHOD request_items.
    RAISE EVENT zkof6_if_orders_view~items_requested
    EXPORTING order_id = orders_for_display[ row ]-order_id.
  ENDMETHOD.

  METHOD zkof6_if_orders_view~show_items.
    DATA popup_items TYPE zkof6_cl_order=>item_table.
    popup_items = items.

    TRY.
        cl_salv_table=>factory(
          IMPORTING
            r_salv_table   = DATA(popup)
          CHANGING
            t_table        = popup_items
        ).
        popup->set_screen_popup(
          EXPORTING
            start_column = 20
            end_column   = 90
            start_line   = 5
            end_line     = 20
        ).
        popup->get_columns(  )->set_optimize( abap_true ).
        popup->display(  ).
      CATCH cx_salv_error INTO DATA(error).
        MESSAGE error TYPE 'S' DISPLAY LIKE 'E'.
    ENDTRY.
  ENDMETHOD.

  METHOD set_status_color.
    LOOP AT orders_for_display ASSIGNING FIELD-SYMBOL(<order>).
      CASE <order>-status.
        WHEN zkof6_cl_order_status=>new.
          APPEND VALUE #( color-col = col_heading ) TO <order>-color.

        WHEN zkof6_cl_order_status=>partial.
          APPEND VALUE #( color-col = col_total ) TO <order>-color.

        WHEN zkof6_cl_order_status=>completed.
          APPEND VALUE #( color-col = col_positive ) TO <order>-color.
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.

  METHOD zkof6_if_orders_view~show_warning_message.
    MESSAGE message TYPE 'W' DISPLAY LIKE 'S'.
  ENDMETHOD.

ENDCLASS.
