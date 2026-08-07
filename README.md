# Shopping Cart - CommerceCGI Payment Modules

Easy to install payment modules for the CommerceCGI shopping cart.
Multiple payment styles are supported, each covering a different checkout need.

## Downloads by CommerceCGI version

### CommerceCGI v4.6.x (current — target 4.6.3)

* **Smart Screens v2** — gateway hosted checkout (recommended)
  - [Download](./CommerceCGI_v4.6.x/commercecgi_4.6.x_ss2_module.zip)
  - Source: [./CommerceCGI_v4.6.x/src/gateway/PlugnPaySS2-order_lib.pl](./CommerceCGI_v4.6.x/src/gateway/PlugnPaySS2-order_lib.pl)
  - Docs: [package README](./CommerceCGI_v4.6.x/README.md) · [INSTALL_SS2.txt](./CommerceCGI_v4.6.x/INSTALL_SS2.txt)
* **Smart Screens v1** — legacy hosted checkout (`pay.cgi`)
  - [Download](./CommerceCGI_v4.6.x/commercecgi_4.6.x_ss_module.zip)
  - Source: [./CommerceCGI_v4.6.x/src/gateway/PlugnPaySS-order_lib.pl](./CommerceCGI_v4.6.x/src/gateway/PlugnPaySS-order_lib.pl)
  - Docs: [package README](./CommerceCGI_v4.6.x/README.md) · [readme_install.txt](./CommerceCGI_v4.6.x/src/readme_install.txt)

Package overview: [./CommerceCGI_v4.6.x/README.md](./CommerceCGI_v4.6.x/README.md)

## Installation

For complete instructions, open the README inside the zip (or the linked docs above).

### CommerceCGI 4.6.x — Smart Screens v2

1. Download [commercecgi_4.6.x_ss2_module.zip](./CommerceCGI_v4.6.x/commercecgi_4.6.x_ss2_module.zip).
2. Upload `PlugnPaySS2-order_lib.pl` into the cart’s `gateway` folder (`chmod 755`).
3. Activate **PlugnPaySS2** under CommerceCGI admin.
4. Set Gateway Account and currency (checkout URL is fixed to `https://pay1.plugnpay.com/pay/`).

- Quick install: [CommerceCGI_v4.6.x/INSTALL_SS2.txt](./CommerceCGI_v4.6.x/INSTALL_SS2.txt)

### CommerceCGI 4.6.x — Smart Screens v1 (legacy)

1. Download [commercecgi_4.6.x_ss_module.zip](./CommerceCGI_v4.6.x/commercecgi_4.6.x_ss_module.zip).
2. Upload `PlugnPaySS-order_lib.pl` into the cart’s `gateway` folder (`chmod 755`).
3. Activate and configure under CommerceCGI admin.
4. In PlugnPay admin, disable **Use Transition Page** so returns use POST.

## Usage

### Smart Screens v2

* Hosted checkout at `https://pay1.plugnpay.com/pay/`.
* CommerceCGI does **not** collect sensitive payment data at checkout.
* Customer is redirected to PlugnPay, then returned via POST after approval or decline.
* Authorization-only (`pb_post_auth=no`); settle / capture in PlugnPay Merchant Admin.
* Return checks: amount, gateway account, and cart id (ZenCart SS2 parity).
* No Remote Client Password required.
* Module version **1.0.0** for CommerceCGI **4.6.3** / 4.6.x.
* No public demo account — use merchant-supplied credentials.

### Smart Screens v1 (legacy)

* Hosted checkout at `https://pay1.plugnpay.com/payment/pay.cgi`.
* Prefer Smart Screens **v2** for new installs.
* Order line items are not sent to PlugnPay; use cart order tracking and email notifications.

## Repository layout

```
shopping-cart-CommerceCGI/
  README.md
  CommerceCGI_v4.6.x/     # 4.6.x — Smart Screens v1 + v2
    INSTALL_SS2.txt
    commercecgi_4.6.x_ss_module.zip
    commercecgi_4.6.x_ss2_module.zip
    src/                  # development source
```

## Support

Provided AS IS. See [PlugnPay docs](https://docs.plugnpay.com/) and the module README for integration details.
