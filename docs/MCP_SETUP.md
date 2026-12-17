# Store Studio MCP Setup

This guide explains how to connect an MCP client (such as Claude Desktop, Cursor, or another Streamable HTTP client) to your Store Studio store.

The MCP server runs as an optional container (`mcp`) on your private Docker network and talks to the Spring Boot backend using a read-only Store API key.

## 1. Create a Store API key

1. Sign in as the store owner/seller and open **Seller → API Keys** (`/seller/api-keys`).
2. Create a new key and enable the read scopes you need. For all 12 tools, select:
   - `products:read`
   - `orders:read`
   - `analytics:read`
   - `settings:read`
3. Copy the generated key (`store_sk_...`). It is shown only once.

For API key endpoints and CLI management, see [MCP API Keys](MCP_API_KEYS.md).

## 2. Configure `.env`

Add your store key and a separate client bearer token to `.env` in the repository root (see [.env.example](../.env.example)):

```bash
# Store Studio API key created in Seller -> API Keys
STORE_API_KEY=store_sk_your_key_here

# Bearer token your MCP client sends to the MCP server
MCP_UPSTREAM_TOKEN=replace_with_a_long_random_token

# Optional: hostname (without scheme) if accessed over HTTPS via gateway/reverse proxy
# MCP_PUBLIC_HOST=store.example.com
```

Generate a strong `MCP_UPSTREAM_TOKEN`:

```bash
openssl rand -hex 32
```

Use two different secrets:
- `MCP_UPSTREAM_TOKEN`: authenticates your MCP client to the Python MCP server.
- `STORE_API_KEY`: authenticates the Python MCP server to Store Studio (`/api/v1/mcp/*`).

## 3. Start the MCP server

Start the full stack with MCP enabled:

```bash
docker compose --profile mcp up -d --build
# or:
make up MCP=true
```

Or enable it on an already running store:

```bash
make mcp-up
```

Check logs or stop the MCP container without stopping the store:

```bash
make mcp-logs
make mcp-down
```

By default:
- On the host, the MCP server listens on `127.0.0.1:8000` (`/mcp`).
- Inside the gateway, Caddy forwards `/mcp*` over HTTPS to the `mcp` container. If you connect through your domain instead of `127.0.0.1`, set `MCP_PUBLIC_HOST` in `.env` so host-header validation allows that hostname.

## 4. Connect an MCP client

Configure your client to use the Streamable HTTP endpoint with `Authorization: Bearer <MCP_UPSTREAM_TOKEN>`.

Example client configuration for local access:

```json
{
  "mcpServers": {
    "store-studio": {
      "url": "http://127.0.0.1:8000/mcp",
      "headers": {
        "Authorization": "Bearer YOUR_MCP_UPSTREAM_TOKEN"
      }
    }
  }
}
```

If connecting remotely through your HTTPS domain, replace the URL with `https://your-domain.com/mcp` and set `MCP_PUBLIC_HOST=your-domain.com` in `.env`.

## 5. Run your first tool

Once connected, the client should list 12 read-only tools across four scopes:
- `products:read`: `list_products`, `get_product`, `get_low_stock_products`, `get_inventory_summary`
- `orders:read`: `list_orders`, `get_order_details`, `get_best_sellers`, `compare_sales`
- `analytics:read`: `get_sales_summary`
- `settings:read`: `get_store_settings`, `get_shipping_settings`
- Combined (`analytics:read`, `orders:read`, `products:read`): `get_daily_briefing`

Try asking your client to run `list_products` (for example, `"List my store products"`).

See [the MCP server README](../app/mcp/README.md) for the full tool reference.

## 6. Customer data and privacy

> [!WARNING]
> Order tools under `orders:read` (especially `get_order_details`) can return customer contact details and delivery information (name, email, phone number, and shipping address).

Only enable `orders:read` when needed, keep `.env` private, and avoid connecting untrusted MCP clients or logging full tool responses where customer data should not be stored.

## 7. Rotate or revoke credentials

- **Revoke a Store API key immediately:** delete/revoke it in **Seller → API Keys** (or via `DELETE /api/v1/owner/api-keys/{id}`). Existing calls stop immediately.
- **Rotate `STORE_API_KEY`:** create a new key in **Seller → API Keys**, replace `STORE_API_KEY` in `.env`, run `make mcp-up` (or `docker compose --profile mcp up -d mcp`), then revoke the old key.
- **Rotate `MCP_UPSTREAM_TOKEN`:** generate a new value with `openssl rand -hex 32`, update `.env`, run `make mcp-up`, and update the Bearer token in your MCP client config.
