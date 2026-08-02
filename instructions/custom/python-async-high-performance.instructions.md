# High-Performance Python & AsyncIO Instructions

## Python Coding Directives
- **Non-Blocking Execution**: Never call blocking synchronous I/O functions (`requests.get`, `time.sleep`) inside `async` event loops. Use `httpx`, `aiofiles`, or `asyncio.sleep`.
- **Resource Management**: Use async context managers (`async with`) for database connections, HTTP client sessions, and socket pools.
- **Error Handling & Resilience**: Wrap external RPC and network calls in exponential backoff retry handlers (`tenacity`) with strict timeouts (`asyncio.wait_for`).
- **Memory Optimization**: Use generators, iterators, or streaming responses when handling large JSON payloads or log streams.
