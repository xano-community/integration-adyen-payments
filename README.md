# Adyen Integration for Xano

Accept and manage online payments with Adyen's Checkout API. List available payment methods, create hosted payment sessions, charge shoppers, and capture or refund authorised payments directly from your Xano backend.

## Functions

| Function | Description |
| --- | --- |
| `adyen_get_payment_methods` | Retrieve the payment methods available for a transaction. |
| `adyen_create_payment_session` | Create a hosted Adyen Checkout session. |
| `adyen_make_payment` | Charge a shopper using an encrypted payment method. |
| `adyen_capture_payment` | Capture an authorised payment, in full or partially. |
| `adyen_refund_payment` | Refund a captured payment, in full or partially. |

## Install

### Option A — Ask Claude Code

With the [Xano MCP](https://github.com/xano-labs/mcp-server) enabled in Claude Code, paste this into Claude:

> Install the integration at https://github.com/xano-community/integration-adyen-payments into my Xano workspace.

Claude will clone the repo and push the functions to your workspace.

### Option B — Use the Xano CLI

1. Install and authenticate the [Xano CLI](https://docs.xano.com/cli):
   ```sh
   npm install -g @xano/cli
   xano auth
   ```

2. Clone and push this integration:
   ```sh
   git clone https://github.com/xano-community/integration-adyen-payments.git
   cd integration-adyen-payments
   xano workspace:push . -w <your-workspace-id>
   ```

   Replace `<your-workspace-id>` with the ID from `xano workspace:list`.

## Configure Credentials

1. Log in to your Adyen Customer Area (test: ca-test.adyen.com). 2. Go to Developers > API credentials and create or select a credential, then generate an API key. 3. Note your merchant account name from Account > Merchant accounts. 4. In Xano, set the environment variables: ADYEN_API_KEY (your generated API key), ADYEN_MERCHANT_ACCOUNT (your merchant account name), and ADYEN_CHECKOUT_URL (https://checkout-test.adyen.com/v71 for test, or your live endpoint prefix URL for production).

Environment variables used by this integration:

- `ADYEN_API_KEY`
- `ADYEN_CHECKOUT_URL`
- `ADYEN_MERCHANT_ACCOUNT`

See `.env.example` for a template.

## Usage

Call any function from another function, task, or API endpoint using `function.run`:

```xs
function.run "adyen_get_payment_methods" {
  input = {
    // See function signature for required parameters
  }
} as $result
```

## Function Reference

### `adyen_get_payment_methods`

Queries Adyen for the payment methods available to a shopper, optionally filtered by amount, country, and channel. Use the result to render Drop-in or build a custom checkout UI showing only the methods relevant to the transaction.

### `adyen_create_payment_session`

Creates a payment session that Adyen's Drop-in and Components use to handle the full payment flow on the client. Returns a session id and encrypted sessionData you pass to the Adyen Web SDK, so you avoid handling raw card data on your server.

### `adyen_make_payment`

Submits a payment request to Adyen using an encrypted payment method captured on the client (card, wallet, or local method). Returns a pspReference and resultCode (e.g. Authorised, Refused) plus any action required for redirect or 3D Secure flows.

### `adyen_capture_payment`

Captures funds for a previously authorised payment, identified by its pspReference. Supports partial captures by specifying a smaller amount. Adyen acknowledges the request synchronously with status 'received'; the final outcome arrives via a CAPTURE webhook.

### `adyen_refund_payment`

Refunds a captured payment, identified by its pspReference, returning money to the shopper. Supports partial refunds by specifying a smaller amount. Adyen acknowledges the request synchronously with status 'received'; the final outcome arrives via a REFUND webhook.

## License

MIT — see [LICENSE](./LICENSE).
