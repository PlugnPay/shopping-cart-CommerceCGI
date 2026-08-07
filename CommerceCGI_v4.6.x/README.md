# CommerceCGI 4.6.x — PlugnPay Payment Modules (legacy)

Legacy packages for CommerceCGI **4.6.x** (tested against 4.6.1).

## Choose a module

| | Smart Screens v1 |
|---|---|
| Download | [commercecgi_4.6.x_ss_module.zip](./commercecgi_4.6.x_ss_module.zip) |
| Source | [src/](./src/) |
| Checkout | Hosted redirect (`pay.cgi`) |
| Card data on your server | No |
| Status | Legacy |

## Smart Screens v1 (hosted)

- Source: [src/](./src/) (`gateway/PlugnPaySS-order_lib.pl`)
- Download: [commercecgi_4.6.x_ss_module.zip](./commercecgi_4.6.x_ss_module.zip)
- Install notes: [src/readme_install.txt](./src/readme_install.txt)

Hosted checkout at `https://pay1.plugnpay.com/payment/pay.cgi`. CommerceCGI does **not** collect card data; the customer pays on PlugnPay’s billing page and returns via POST.

## Install steps

1. Download [commercecgi_4.6.x_ss_module.zip](./commercecgi_4.6.x_ss_module.zip).
2. Upload `gateway/PlugnPaySS-order_lib.pl` into the cart’s `gateway` folder (`.pl` files should be `chmod 755`).
3. Activate and configure the gateway in the CommerceCGI admin area (publisher name, merchant email, payment script URL, cards allowed, ship-info flag).
4. In PlugnPay admin, ensure **Use Transition Page** is unchecked so the return to the cart uses POST (not GET).

## Development layout

```
CommerceCGI_v4.6.x/
  README.md
  commercecgi_4.6.x_ss_module.zip
  src/
    gateway/PlugnPaySS-order_lib.pl
    readme_install.txt
```
