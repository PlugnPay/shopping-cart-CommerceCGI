# CommerceCGI 4.6.x — PlugnPay Payment Modules

Packages for CommerceCGI **4.6.x** (SS2 developed for **4.6.3**).

## Choose a module

| | Smart Screens v1 (legacy) | Smart Screens v2 (current) |
|---|---|---|
| Gateway id | `PlugnPaySS` | `PlugnPaySS2` |
| Download | [commercecgi_4.6.x_ss_module.zip](./commercecgi_4.6.x_ss_module.zip) | [commercecgi_4.6.x_ss2_module.zip](./commercecgi_4.6.x_ss2_module.zip) |
| Source | [src/gateway/PlugnPaySS-order_lib.pl](./src/gateway/PlugnPaySS-order_lib.pl) | [src/gateway/PlugnPaySS2-order_lib.pl](./src/gateway/PlugnPaySS2-order_lib.pl) |
| Checkout | Hosted `pay.cgi` | Hosted `https://pay1.plugnpay.com/pay/` |
| Card data on your server | No | No |
| Auth mode | Gateway-hosted (legacy fields) | Auth-only (`pb_post_auth=no`); settle in PlugnPay Admin |
| Status | Legacy | Current (v1.0.0) |

## Smart Screens v2 (hosted) — recommended

- Source: [src/gateway/PlugnPaySS2-order_lib.pl](./src/gateway/PlugnPaySS2-order_lib.pl)
- Download: [commercecgi_4.6.x_ss2_module.zip](./commercecgi_4.6.x_ss2_module.zip)
- Quick install: [INSTALL_SS2.txt](./INSTALL_SS2.txt)
- Install notes: [src/readme_install_ss2.txt](./src/readme_install_ss2.txt)

Hosted checkout at `https://pay1.plugnpay.com/pay/`. CommerceCGI does **not** collect card data. Abilities match ZenCart PlugnPaySs2 v1.0.1: auth-only, POST return, amount/account/cart_id checks, masked card on return, no Remote Client Password.

### Install steps (SS2)

1. Download [commercecgi_4.6.x_ss2_module.zip](./commercecgi_4.6.x_ss2_module.zip).
2. Upload `gateway/PlugnPaySS2-order_lib.pl` into the cart’s `gateway` folder (`chmod 755`).
3. Activate **PlugnPaySS2** in CommerceCGI admin and set Gateway Account and currency. Checkout always posts to `https://pay1.plugnpay.com/pay/` (not merchant-configurable).

## Smart Screens v1 (legacy)

- Source: [src/](./src/) (`gateway/PlugnPaySS-order_lib.pl`)
- Download: [commercecgi_4.6.x_ss_module.zip](./commercecgi_4.6.x_ss_module.zip)
- Install notes: [src/readme_install.txt](./src/readme_install.txt)

Legacy hosted checkout at `pay.cgi`. Prefer Smart Screens **v2** for new installs.

## Development layout

```
CommerceCGI_v4.6.x/
  README.md
  INSTALL_SS2.txt
  commercecgi_4.6.x_ss_module.zip
  commercecgi_4.6.x_ss2_module.zip
  src/
    gateway/PlugnPaySS-order_lib.pl
    gateway/PlugnPaySS2-order_lib.pl
    readme_install.txt
    readme_install_ss2.txt
```
