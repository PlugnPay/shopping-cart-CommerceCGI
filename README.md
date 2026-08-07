# Shopping Cart - CommerceCGI Payment Modules

Easy to install payment modules for the CommerceCGI shopping cart.
Multiple payment styles may be supported over time; this repo currently offers a legacy hosted checkout module.

## Downloads by CommerceCGI version

### CommerceCGI v4.6.x (legacy)

* **Smart Screens v1** — gateway hosted checkout
  - [Download](./CommerceCGI_v4.6.x/commercecgi_4.6.x_ss_module.zip)
  - Source: [./CommerceCGI_v4.6.x/src/](./CommerceCGI_v4.6.x/src/) (`gateway/PlugnPaySS-order_lib.pl`)
  - Docs: [package README](./CommerceCGI_v4.6.x/README.md) · [readme_install.txt](./CommerceCGI_v4.6.x/src/readme_install.txt)

Package overview: [./CommerceCGI_v4.6.x/README.md](./CommerceCGI_v4.6.x/README.md)

## Installation

For complete instructions, open the README inside the zip (or the linked docs above).

### CommerceCGI 4.6.x

1. Download [commercecgi_4.6.x_ss_module.zip](./CommerceCGI_v4.6.x/commercecgi_4.6.x_ss_module.zip).
2. Upload `PlugnPaySS-order_lib.pl` into the cart’s `gateway` folder (`chmod 755`).
3. Activate and configure under CommerceCGI admin.
4. In PlugnPay admin, disable **Use Transition Page** so returns use POST.

## Usage

### Smart Screens v1 (legacy)

* Hosted checkout at `https://pay1.plugnpay.com/payment/pay.cgi`.
* CommerceCGI does **not** collect sensitive payment data at checkout.
* Customer is redirected to PlugnPay, then returned to CommerceCGI after approval or decline.
* Order line items are **not** sent to PlugnPay; use the cart’s order tracking and email notifications for purchase details.
* HTTPS on your store is not required for this hosted flow, but is still recommended.
* For CommerceCGI **4.6.x** (created for 4.6.1). Provided AS IS with limited support.

## Repository layout

```
shopping-cart-CommerceCGI/
  README.md
  CommerceCGI_v4.6.x/     # legacy (4.6.x) — Smart Screens v1
    README.md
    commercecgi_4.6.x_ss_module.zip
    src/                  # development source (copy gateway file into cart)
```

## Support

Provided AS IS. See [PlugnPay docs](https://docs.plugnpay.com/) and the module README for integration details.
