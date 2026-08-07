=================================================
Plug 'n Pay - Smart Screens v2
Payment Module for CommerceCGI v4.6.x (4.6.3)
Module version: 1.0.0
=================================================

***** IMPORTANT NOTES *****
This module is provided "AS IS". Limited technical support assistance will
be given to help diagnose/address problems with this module.

This module redirects customers to PlugnPay hosted Smart Screens
(https://pay1.plugnpay.com/pay/). CommerceCGI does NOT collect sensitive
payment data at checkout. HTTPS on your store is strongly recommended for
return URL / session handling.

Authorization is auth-only (pb_post_auth=no). Capture / void / refund are
performed in PlugnPay Merchant Admin — not from CommerceCGI.

No Remote Client Password is required for Smart Screens v2.

Compatible with CommerceCGI 4.6.x (developed for 4.6.3). Abilities aligned
with ZenCart PlugnPay Smart Screens v2 (v1.0.1): hosted /pay/, auth-only,
POST return, amount/account/cart checks, masked card data on return.
***************************

Installation:

1. Upload gateway/PlugnPaySS2-order_lib.pl into the cart's gateway/ folder.
2. chmod 755 the .pl file.
3. In CommerceCGI admin, activate the PlugnPaySS2 gateway and set:
     - Gateway Account (PlugnPay Username)
     - Currency Code (USD, CAD, GBP, EUR, AUD, or NZD)
   Checkout always posts to https://pay1.plugnpay.com/pay/
   (fixed in the module; not merchant-configurable).

   The Manager writes configuration/PlugnPaySS2-user_lib.pl — that
   directory must be writable by the web server user.
4. Place a test order.

Optional: create configuration/PlugnPaySS2-user_lib.pl with HTML fragment
variables ($PlugnPaySS2_order_form_top1, etc.) to customize the order form.
The module runs without this file.

If you run into problems:

- Confirm the file is in gateway/ and chmod 755.
- Confirm Gateway Account matches your PlugnPay username.
- Ensure your store can receive the POST return (pb_transition_type=post).

-----------------------------------------------------------------------------
Updates:

08/07/26
- Initial Smart Screens v2 module for CommerceCGI 4.6.3 (v1.0.0).
