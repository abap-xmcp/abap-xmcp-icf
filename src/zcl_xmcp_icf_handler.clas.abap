"! <p class="shorttext synchronized" lang="en">XMCP: Handler of the SICF service</p>
"! Adapter for a service node in transaction SICF (on-premise): copies the
"! request into the plain structure of the core and the answer back. The
"! server is named by the path behind the node: <em>.../sales/orders</em>.
CLASS zcl_xmcp_icf_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_http_extension.

    "! The work of the handler, separated from the server object for tests
    METHODS answer
      IMPORTING request  TYPE REF TO if_http_request
                response TYPE REF TO if_http_response.

ENDCLASS.


CLASS zcl_xmcp_icf_handler IMPLEMENTATION.

  METHOD if_http_extension~handle_request.
    answer( request  = server->request
            response = server->response ).
  ENDMETHOD.

  METHOD answer.
    DATA plain TYPE zif_xmcp_protocol=>ty_request.
    DATA fields TYPE tihttpnvp.

    plain-method = request->get_method( ).
    plain-path = request->get_header_field( '~path_info' ).
    plain-body = request->get_cdata( ).
    request->get_header_fields( CHANGING fields = fields ).
    LOOP AT fields ASSIGNING FIELD-SYMBOL(<field>).
      APPEND VALUE #( name  = <field>-name
                      value = <field>-value ) TO plain-headers.
    ENDLOOP.

    DATA(result) = zcl_xmcp_endpoint=>handle_registered( plain ).

    response->set_status( code   = result-status
                          reason = `` ).
    LOOP AT result-headers ASSIGNING FIELD-SYMBOL(<header>).
      response->set_header_field( name  = <header>-name
                                  value = <header>-value ).
    ENDLOOP.
    IF result-body IS NOT INITIAL.
      response->set_cdata( result-body ).
    ENDIF.
  ENDMETHOD.

ENDCLASS.
