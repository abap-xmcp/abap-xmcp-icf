*"* use this source file for your ABAP unit test classes

"! Request and response are test doubles; the registry table is replaced by a double
CLASS ltc_handler DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    CLASS-DATA environment TYPE REF TO if_osql_test_environment.

    DATA request TYPE REF TO if_http_request.
    DATA response TYPE REF TO if_http_response.

    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.

    "! A correct call of the tool echo of the self-test server
    METHODS given_request
      IMPORTING method TYPE string DEFAULT `POST`
                path   TYPE string DEFAULT `/xmcp/selftest`.

    METHODS expect
      IMPORTING status TYPE i
                body   TYPE string OPTIONAL.

    METHODS run_and_verify.

    METHODS answers_registered_server FOR TESTING.
    METHODS answers_unknown_server FOR TESTING.
    METHODS refuses_get FOR TESTING.

ENDCLASS.


CLASS ltc_handler IMPLEMENTATION.

  METHOD class_setup.
    environment = cl_osql_test_environment=>create( VALUE #( ( 'ZXMCP_SERVER' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    environment->destroy( ).
  ENDMETHOD.

  METHOD setup.
    environment->clear_doubles( ).
    NEW zcl_xmcp_selftest_install( )->run( ).
    request ?= cl_abap_testdouble=>create( 'IF_HTTP_REQUEST' ).
    response ?= cl_abap_testdouble=>create( 'IF_HTTP_RESPONSE' ).
  ENDMETHOD.

  METHOD given_request.
    DATA fields TYPE tihttpnvp.

    fields = VALUE #( ( name = `mcp-protocol-version` value = `2026-07-28` )
                      ( name = `mcp-method` value = `tools/call` )
                      ( name = `mcp-name` value = `echo` ) ).

    cl_abap_testdouble=>configure_call( request )->returning( method ).
    request->get_method( ).
    cl_abap_testdouble=>configure_call( request )->returning( path ).
    request->get_header_field( '~path_info' ).
    cl_abap_testdouble=>configure_call( request )->returning(
        `{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"echo","arguments":{"text":"hello"},` &&
        `"_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{}}}}` ).
    request->get_cdata( ).
    cl_abap_testdouble=>configure_call( request )->ignore_all_parameters( )->set_parameter( name  = 'FIELDS'
                                                                                           value = fields ).
    request->get_header_fields( CHANGING fields = fields ).
  ENDMETHOD.

  METHOD expect.
    cl_abap_testdouble=>configure_call( response )->and_expect( )->is_called_once( ).
    response->set_status( code   = status
                          reason = `` ).
    IF body IS INITIAL.
      cl_abap_testdouble=>configure_call( response )->ignore_all_parameters( )->and_expect( )->is_never_called( ).
      response->set_cdata( `` ).
      " No header against sniffing where there is nothing to sniff
      cl_abap_testdouble=>configure_call( response )->and_expect( )->is_never_called( ).
      response->set_header_field( name  = `X-Content-Type-Options`
                                  value = `nosniff` ).
    ELSE.
      cl_abap_testdouble=>configure_call( response )->and_expect( )->is_called_once( ).
      response->set_cdata( body ).
      cl_abap_testdouble=>configure_call( response )->and_expect( )->is_called_once( ).
      response->set_header_field( name  = `X-Content-Type-Options`
                                  value = `nosniff` ).
    ENDIF.
  ENDMETHOD.

  METHOD run_and_verify.
    NEW zcl_xmcp_icf_handler( )->answer( request  = request
                                         response = response ).
    cl_abap_testdouble=>verify_expectations( response ).
  ENDMETHOD.

  METHOD answers_registered_server.
    given_request( ).
    expect( status = 200
            body   = `{"jsonrpc":"2.0","id":1,"result":{"resultType":"complete","content":[{"type":"text","text":"hello"}],"isError":false}}` ).
    cl_abap_testdouble=>configure_call( response )->and_expect( )->is_called_once( ).
    response->set_header_field( name  = `Content-Type`
                                value = `application/json` ).
    run_and_verify( ).
  ENDMETHOD.

  METHOD answers_unknown_server.
    given_request( path = `/xmcp/nobody` ).
    expect( status = 404
            body   = `{"jsonrpc":"2.0","id":null,"error":{"code":-32600,"message":"Unknown server: xmcp/nobody"}}` ).
    run_and_verify( ).
  ENDMETHOD.

  METHOD refuses_get.
    given_request( method = `GET` ).
    expect( 405 ).
    cl_abap_testdouble=>configure_call( response )->and_expect( )->is_called_once( ).
    response->set_header_field( name  = `Allow`
                                value = `POST` ).
    run_and_verify( ).
  ENDMETHOD.

ENDCLASS.
