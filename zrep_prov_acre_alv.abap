REPORT zrep_prov_acre_alv.

TYPE-POOLS: abap.

TYPES: BEGIN OF ty_output,
         partner_type TYPE char10,
         partner_id   TYPE char10,
         name1        TYPE char35,
         city         TYPE char35,
         country      TYPE land1,
       END OF ty_output.

TYPES ty_output_tab TYPE STANDARD TABLE OF ty_output WITH EMPTY KEY.

SELECT-OPTIONS:
  s_lifnr FOR lfa1-lifnr,
  s_kunnr FOR kna1-kunnr.

CLASS lcl_report DEFINITION.
  PUBLIC SECTION.
    METHODS run.
  PRIVATE SECTION.
    METHODS get_data
      RETURNING VALUE(rt_output) TYPE ty_output_tab.
    METHODS display_alv
      IMPORTING it_output TYPE ty_output_tab.
ENDCLASS.

CLASS lcl_report IMPLEMENTATION.
  METHOD run.
    DATA(lt_output) = get_data( ).
    display_alv( lt_output ).
  ENDMETHOD.

  METHOD get_data.
    DATA lt_output TYPE ty_output_tab.

    IF s_lifnr IS NOT INITIAL.
      SELECT lifnr,
             name1,
             ort01,
             land1
        FROM lfa1
        INTO TABLE @DATA(lt_vendors)
        WHERE lifnr IN @s_lifnr.

      lt_output = VALUE #( BASE lt_output
        FOR ls_vendor IN lt_vendors
        ( partner_type = 'PROVEEDOR'
          partner_id   = ls_vendor-lifnr
          name1        = ls_vendor-name1
          city         = ls_vendor-ort01
          country      = ls_vendor-land1 ) ).
    ENDIF.

    IF s_kunnr IS NOT INITIAL.
      SELECT kunnr,
             name1,
             ort01,
             land1
        FROM kna1
        INTO TABLE @DATA(lt_creditors)
        WHERE kunnr IN @s_kunnr.

      lt_output = VALUE #( BASE lt_output
        FOR ls_creditor IN lt_creditors
        ( partner_type = 'CLIENTE'
          partner_id   = ls_creditor-kunnr
          name1        = ls_creditor-name1
          city         = ls_creditor-ort01
          country      = ls_creditor-land1 ) ).
    ENDIF.

    rt_output = lt_output.
  ENDMETHOD.

  METHOD display_alv.
    IF it_output IS INITIAL.
      MESSAGE 'No se encontraron registros para los criterios seleccionados.' TYPE 'S'.
      RETURN.
    ENDIF.

    DATA(lo_alv) = NEW cl_salv_table( ).
    cl_salv_table=>factory(
      IMPORTING
        r_salv_table = lo_alv
      CHANGING
        t_table      = it_output ).

    lo_alv->get_columns( )->set_optimize( abap_true ).
    lo_alv->get_functions( )->set_all( abap_true ).
    lo_alv->display( ).
  ENDMETHOD.
ENDCLASS.

START-OF-SELECTION.
  NEW lcl_report( )->run( ).
