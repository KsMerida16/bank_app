from __future__ import annotations

import asyncio
import json
import os

import mcp.types as types
from firebase_admin import firestore, initialize_app
from mcp.server import Server
from mcp.server.stdio import stdio_server

from bank_data import FirestoreBankData
from bank_tools import BankTools

server = Server("bank-app-tools")
_tools: BankTools | None = None


def _get_tools() -> BankTools:
    global _tools
    if _tools is None:
        uid = os.environ.get("MCP_USER_ID", "").strip()
        if not uid:
            raise RuntimeError("Define MCP_USER_ID con el uid del usuario de prueba.")
        initialize_app()
        _tools = BankTools(uid, FirestoreBankData(firestore.client()))
    return _tools


@server.list_tools()
async def list_tools() -> list[types.Tool]:
    return [
        types.Tool(
            name=t["name"], description=t["description"], inputSchema=t["input_schema"]
        )
        for t in _get_tools().schemas()
    ]


@server.call_tool()
async def call_tool(name: str, arguments: dict) -> list[types.TextContent]:
    outcome = _get_tools().call(name, arguments or {})
    return [types.TextContent(type="text", text=json.dumps(outcome.result, ensure_ascii=False))]


async def _main() -> None:
    async with stdio_server() as (read, write):
        await server.run(read, write, server.create_initialization_options())


if __name__ == "__main__":
    asyncio.run(_main())
