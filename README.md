<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="client/public/store-studio-logo-light.svg">
    <img src="client/public/store-studio-logo-light.svg" alt="Store Studio" width="94" height="94">
  </picture>

  # Store Studio

  **Your store. Your style. Your rules.**

  A free, open-source e-commerce platform you can customize and host yourself.  
  **One installation. One store. Full control.**

  [Explore features](#what-you-can-do) · [Getting started](#getting-started) · [Screenshots](#screenshots) · [Developer guide](DEV_README.md)
</div>

---

## Make it yours

Store Studio gives independent sellers a ready-to-customize online shop, without requiring a hosted store-building subscription. Install it on your own server, create an owner account, design your storefront, add products, and start accepting order requests.

Every installation belongs to **one business**. Customers see *your* storefront, not a marketplace or the Store Studio promotional page. The owner and authorized staff manage everything behind a private dashboard.

## What you can do

| Beautiful storefront | Store management |
|:--|:--|
| Choose **Minimal, Modern, or Editorial** layouts | Manage products, categories, inventory and pricing |
| Customize logos, colors, fonts, hero imagery and sections | Upload product photos, videos and storefront media |
| Keep edits for each template when switching between designs | Crop, zoom and reposition product images |
| Browse on desktop, tablet and mobile | Manage orders and shipping rules |
| Search and filter the catalog; use a shopping cart | Moderate customer reviews and configure your store |
| Feature collections and selected products | View order activity and dashboard summaries |

### Flexible checkout

Sellers can choose payment terms **for each product**:

- **Cash on delivery (COD):** pay on delivery.
- **Deposit + COD:** pay a specified percentage before dispatch and the balance on delivery.
- **Full prepayment:** payment required before dispatch.

**Important:** Store Studio does **not** collect online payments. Checkout submits an **order request**; any required advance is arranged outside the platform and manually marked as received by the seller. Don't present an order request as an already-paid order.

### Your brand, not ours

Start with the included generic branding or upload your own logos, colors, and media. The optional ring-size guide is off by default, so it won't appear in stores that don't sell rings. Each template keeps its own visual configuration.

### Optional AI integration

Store Studio includes an optional Model Context Protocol (MCP) server that connects compatible AI assistants and agents to your store.

- Browse and manage products.
- Monitor inventory and stock levels.
- Access and manage orders.
- Retrieve store analytics.
- Access supported store settings.

The MCP server runs as a separate Docker container and communicates with Store Studio through its authenticated API.

It is disabled by default. Store Studio remains fully functional without it.

![Storefront](docs/screenshots/poster.png)

## Getting started

### 1. Clone the repository

```bash
git clone --recurse-submodules https://github.com/Seraph919/Store-Studio.git
cd Store-Studio
```

This also downloads the optional MCP server.

### 2. Configure your installation

Follow the [Installation guide](INSTALLATION.md) to configure your `.env` file and installation credentials.

### 3. Start Store Studio

**Standard installation:**

```bash
make up
```

**Installation with MCP support:**

```bash
make up MCP=true
```

The MCP server is disabled by default and requires additional configuration. See the [MCP setup guide](docs/MCP_SETUP.md) before enabling it.

### 4. Set up your store

- Open the application and complete the setup wizard.
- Create your owner account.
- Customize your storefront.
- Add products and configure delivery and payment terms.

### 5. Optional MCP integration

Enable the MCP server on an existing installation:

```bash
make mcp-up
```

Disable it without stopping your store:

```bash
make mcp-down
```

See the [MCP setup guide](docs/MCP_SETUP.md) and [MCP server documentation](app/mcp/README.md) for configuration
and supported clients.

### Demo storefront

Store Studio supports an optional demo storefront with fictional
products, photos, and homepage content. Use it for evaluation only.
See [Demo seeding](docs/DEMO_SEEDING.md).

For prerequisites, configuration, architecture, and production
deployment, refer to the [Developer guide](DEV_README.md)
and [Installation guide](INSTALLATION.md).

## Documentation

- [Developer guide: setup, architecture, tooling and deployment](DEV_README.md)
- [Installation and first-time owner setup](INSTALLATION.md)
- [Storefront templates and customization](docs/Storefronts.md)
- [R2 media and image framing](docs/R2_MEDIA_AND_FRAMING.md)
- [Checkout payment policies](docs/PAYMENT_TERMS.md)
- [MCP setup guide](docs/MCP_SETUP.md) and [MCP API keys](docs/MCP_API_KEYS.md)
- [Contributing](CONTRIBUTING.md) · [Security](SECURITY.md)

## Open source

Store Studio is distributed under the [MIT License](LICENSE). You can adapt it for your own storefront or client projects, subject to the license and any separately licensed third-party assets and dependencies.

Contributions and issues are welcome. Please avoid posting real customer information, credentials, or private store data.
