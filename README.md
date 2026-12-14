# abap-xmcp-icf

Package `ZXMCP_ICF` of **XMCP**, a framework for writing
[Model Context Protocol](https://modelcontextprotocol.io) servers in ABAP
(MCP revision `2026-07-28`).

The HTTP adapter for on-premise systems: the handler class `ZCL_XMCP_ICF_HANDLER`
(`IF_HTTP_EXTENSION`) for a node in transaction SICF. The package contains no node;
where the node sits and who may call it is decided in each system. The server is named
by the path behind the node.

Standard ABAP. Needs `abap-xmcp-core`.

## Main repository

Overview of all packages and the order of installation:
[abap-xmcp-core](https://github.com/abap-xmcp/abap-xmcp-core).

## Status

Early development; names and interfaces can still change.
No licence has been chosen yet.
