CLASS zkof6_cl_order_controller DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE .

  PUBLIC SECTION.
    CLASS-METHODS create
      RETURNING VALUE(result) TYPE REF TO zkof6_cl_order_controller.

    METHODS run
      IMPORTING
        exclude_completed TYPE abap_bool
        exclude_partial   TYPE abap_bool
        exclude_new       TYPE abap_bool
        order_id_range    TYPE zkof6_if_order_repository=>ty_order_id_range
        user_range        TYPE zkof6_if_order_repository=>ty_user_range
        date_range        TYPE zkof6_if_order_repository=>ty_date_range
      RETURNING
        VALUE(result)     TYPE abap_bool.

    METHODS handle_pbo.

    METHODS close_view.

  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA repository TYPE REF TO zkof6_if_order_repository.
    DATA view TYPE REF TO zkof6_if_orders_view.

    METHODS constructor
      IMPORTING
        repository TYPE REF TO zkof6_if_order_repository
        view       TYPE REF TO zkof6_if_orders_view.

    METHODS build_status_range
      IMPORTING
        exclude_completed TYPE abap_bool
        exclude_partial   TYPE abap_bool
        exclude_new       TYPE abap_bool
      RETURNING
        VALUE(result)     TYPE zkof6_t_range_status.

    METHODS exclude_status
      IMPORTING
        status        TYPE zkof6_order_status
      RETURNING
        VALUE(result) TYPE zkof6_s_range_status.

    METHODS on_items_requested
      FOR EVENT items_requested OF zkof6_if_orders_view
      IMPORTING order_id.

ENDCLASS.


CLASS zkof6_cl_order_controller IMPLEMENTATION.

  METHOD create.
    result = NEW #(
    repository = NEW zkof6_cl_order_repository(  )
    view = NEW zkof6_cl_orders_view( )
     ).
  ENDMETHOD.

  METHOD constructor.
    me->repository = repository.
    me->view = view.

    SET HANDLER on_items_requested FOR view.
  ENDMETHOD.

  METHOD run.
    DATA(orders) = repository->get_orders_for_report(
    status_range = build_status_range(
                        exclude_completed = exclude_completed
                        exclude_new = exclude_new
                        exclude_partial = exclude_partial )
    order_id = order_id_range
    user = user_range
    date = date_range ).

    IF orders IS INITIAL.
      MESSAGE w025(zkof6_ew_msg) INTO DATA(message).
      view->show_warning_message( message ).
      RETURN.
    ENDIF.
    view->set_orders( orders ).
    result = abap_true.
  ENDMETHOD.

  METHOD build_status_range.
    IF exclude_completed = abap_true.
      APPEND exclude_status( zkof6_cl_order_status=>completed ) TO result.
    ENDIF.

    IF exclude_partial = abap_true.
      APPEND exclude_status( zkof6_cl_order_status=>partial ) TO result.
    ENDIF.

    IF exclude_new = abap_true.
      APPEND exclude_status( zkof6_cl_order_status=>new ) TO result.
    ENDIF.
  ENDMETHOD.

  METHOD exclude_status.
    result = VALUE #( sign = 'E' option = 'EQ' low = status ).
  ENDMETHOD.

  METHOD handle_pbo.
    view->build_alv(  ).
  ENDMETHOD.

  METHOD close_view.
    view->close(  ).
  ENDMETHOD.

  METHOD on_items_requested.
    view->show_items( repository->get_order_item_quantities( order_id ) ).
  ENDMETHOD.

ENDCLASS.
