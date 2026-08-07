#######################################################################
#
#  CommerceCGI 4.6.3 Payment Module
#  PlugnPay Smart Screens v2 (hosted /pay/)
#
#  Modeled on ZenCart PlugnPaySs2 abilities, with v1→v2 field names from:
#    PlugnPay "Smart Screens Conversion.pdf" (rev 09/16/2025)
#    - Hosted checkout fixed at https://pay1.plugnpay.com/pay/ (not merchant-configurable)
#    - Authorization-only (pb_post_auth=no); settle in PlugnPay Admin
#    - POST return (pb_transition_type=post)
#    - Basic return checks: amount, gateway account, cart_id
#    - No Remote Client Password required
#
#  Module version: 1.0.0
#  Last Update: 2026-08-07
#
#######################################################################

#######################################################################
# Gateway Notes
#######################################################################

# Smart Screens v2 field names follow PlugnPay "Smart Screens Conversion.pdf"
# (v1 → v2 mapping). Spec: https://docs.plugnpay.com/docs/integration-specifications-documents/smart-screens-v2-specifications/

#######################################################################
# Gateway Variables
#######################################################################

# These are the values that are used by the manager to configure this gateway.

# Gateway URL is fixed (not merchant-configurable), matching ZenCart SS2.
# Also set $sc_gateway_url for any legacy cart code that still reads it.
$PlugnPaySS2_form_action_url = 'https://pay1.plugnpay.com/pay/';
$sc_gateway_url = $PlugnPaySS2_form_action_url;

# Admin-editable settings only (written to configuration/PlugnPaySS2-user_lib.pl).
# Do NOT include sc_gateway_url — merchants must not change the hosted endpoint.
%sc_gateway_settings = (
  'sc_gateway_publisher_name',  'Gateway Account (PlugnPay Username):',
  'sc_gateway_currency',        'Currency Code (USD, CAD, GBP, EUR, AUD, or NZD):'
);

# Return from /pay/ includes pi_response_status (success|badcard|fraud|...).

$process_variable{'PlugnPaySS2'} = "pi_response_status";

# cart_id is echoed via pt_custom_* and also placed on pb_success_url.

$return_cart_id_variable{'PlugnPaySS2'} = "cart_id";

$check_out_image{'PlugnPaySS2'}  = "complete_order.gif";
$check_out_detail{'PlugnPaySS2'} = "Pay by Credit Card!";

###############################################################################
# Gateway Prep
###############################################################################

sub PlugnPaySS2_load_user_lib {
  return if ($sc_gateway_user_lib_was_loaded =~ /yes/i);
  my $user_lib = "$sc_configuration_directory_path/PlugnPaySS2-user_lib.pl";
  if (-f $user_lib) {
    require $user_lib || &errorcode(__FILE__, __LINE__, $user_lib, "$!", "die", "FILE REQUIRE ERROR", "8");
  }
  $PlugnPaySS2_order_form_top1 = '' unless defined $PlugnPaySS2_order_form_top1;
  $PlugnPaySS2_order_form_top2 = '' unless defined $PlugnPaySS2_order_form_top2;
  $PlugnPaySS2_order_form_bottom1 = '' unless defined $PlugnPaySS2_order_form_bottom1;
  $PlugnPaySS2_order_form_bottom2 = '' unless defined $PlugnPaySS2_order_form_bottom2;
}

# Extract a named custom field from SS2 return POST (pt_custom_name_N / pt_custom_value_N).
sub PlugnPaySS2_custom_value {
  my ($want_name) = @_;
  $want_name = lc($want_name);
  for (my $i = 1; $i <= 10; $i++) {
    my $name = lc($form_data{"pt_custom_name_$i"} || '');
    next unless $name eq $want_name;
    return defined $form_data{"pt_custom_value_$i"} ? $form_data{"pt_custom_value_$i"} : '';
  }
  return defined $form_data{$want_name} ? $form_data{$want_name} : '';
}

# Normalize SS2 return fields into aliases used by CommerceCGI email/log templates.
# Response mappings from Smart Screens Conversion.pdf.
sub PlugnPaySS2_normalize_return_fields {
  # FinalStatus ← pi_response_status
  my $status = lc($form_data{'pi_response_status'} || '');
  $form_data{'FinalStatus'} = $status;

  # orderID ← pt_order_id
  $form_data{'orderID'} = $form_data{'pt_order_id'} if defined $form_data{'pt_order_id'};
  # auth-code ← pt_authorization_code
  $form_data{'auth-code'} = $form_data{'pt_authorization_code'} if defined $form_data{'pt_authorization_code'};
  # resp-code ← pi_response_code
  $form_data{'resp-code'} = $form_data{'pi_response_code'} if defined $form_data{'pi_response_code'};
  # MErrMsg ← pi_error_message
  $form_data{'MErrMsg'} = $form_data{'pi_error_message'} if defined $form_data{'pi_error_message'};
  # avs-code ← pi_avs_response
  $form_data{'avs-code'} = $form_data{'pi_avs_response'} if defined $form_data{'pi_avs_response'};
  # card-amount ← pt_transaction_amount
  $form_data{'card-amount'} = $form_data{'pt_transaction_amount'} if defined $form_data{'pt_transaction_amount'};
  # card-number ← pt_card_number
  $form_data{'CARDNUM'} = $form_data{'pt_card_number'} if defined $form_data{'pt_card_number'};
  # card-type ← pt_card_type
  $form_data{'card-type'} = $form_data{'pt_card_type'} if defined $form_data{'pt_card_type'};

  # Billing / payment name echoes
  if ($form_data{'pt_payment_name'}) {
    $form_data{'card-name'} = $form_data{'pt_payment_name'};
  }
  elsif ($form_data{'pt_billing_name'}) {
    $form_data{'card-name'} = $form_data{'pt_billing_name'};
  }
  $form_data{'card-address1'} = $form_data{'pt_billing_address_1'} if $form_data{'pt_billing_address_1'};
  $form_data{'card-city'} = $form_data{'pt_billing_city'} if $form_data{'pt_billing_city'};
  $form_data{'card-state'} = $form_data{'pt_billing_state'} if $form_data{'pt_billing_state'};
  $form_data{'card-zip'} = $form_data{'pt_billing_postal_code'} if $form_data{'pt_billing_postal_code'};
  $form_data{'card-country'} = $form_data{'pt_billing_country'} if $form_data{'pt_billing_country'};
  $form_data{'email'} = $form_data{'pt_billing_email_address'} if $form_data{'pt_billing_email_address'};
  $form_data{'phone'} = $form_data{'pt_billing_phone_number'} if $form_data{'pt_billing_phone_number'};
  $form_data{'fax'} = $form_data{'pt_billing_fax_number'} if $form_data{'pt_billing_fax_number'};
  $form_data{'company'} = $form_data{'pt_billing_company'} if $form_data{'pt_billing_company'};

  # Amount breakdown echoes (v1 names used by templates)
  $form_data{'subtotal'} = $form_data{'pt_subtotal'} if defined $form_data{'pt_subtotal'} && $form_data{'pt_subtotal'} ne '';
  $form_data{'shipping'} = $form_data{'pt_shipping_amount'} if defined $form_data{'pt_shipping_amount'} && $form_data{'pt_shipping_amount'} ne '';
  $form_data{'tax'} = $form_data{'pt_tax_amount'} if defined $form_data{'pt_tax_amount'} && $form_data{'pt_tax_amount'} ne '';

  my $returned_cart = &PlugnPaySS2_custom_value('cart_id');
  if ($returned_cart eq '' && $form_data{'pt_account_code_1'}) {
    $returned_cart = $form_data{'pt_account_code_1'};
  }
  $form_data{'cart_id'} = $returned_cart if $returned_cart ne '';
}

sub PlugnPaySS2_gateway_prep {
  # Ship-to fallback from bill-to when blank.
  if (! $form_data{'shipname'}) { $form_data{'ship_name'} = $form_data{'card-name'}; }
  if (! $form_data{'address1'}) { $form_data{'address1'} = $form_data{'card-address1'}; }
  if (! $form_data{'city'}) { $form_data{'city'} = $form_data{'card-city'}; }
  if (! $form_data{'state'}) { $form_data{'state'} = $form_data{'card-state'}; }
  if (! $form_data{'zip'}) { $form_data{'zip'} = $form_data{'card-zip'}; }
  if (! $form_data{'country'}) { $form_data{'country'} = $form_data{'card-country'}; }

  $INVOICE = $time;
  &PlugnPaySS2_load_user_lib;

  # Fixed hosted endpoint — never merchant-adjustable
  $PlugnPaySS2_form_action_url = 'https://pay1.plugnpay.com/pay/';
  $sc_gateway_url = $PlugnPaySS2_form_action_url;

  if (!$sc_gateway_currency) {
    $sc_gateway_currency = 'USD';
  }
  # Conversion.pdf: currency → pt_currency (uppercase)
  $PnPSS2_currency = uc($sc_gateway_currency);

  # Fixed behavior flags (auth-only hosted checkout)
  $PnPSS2_client_identifier = 'CommerceCGI_SS2';          # client → pt_client_identifier
  $PnPSS2_pb_post_auth = 'no';                            # authpostauth → pb_post_auth
  $PnPSS2_pb_transition_type = 'post';                    # transition_type → pb_transition_type
  $PnPSS2_pd_collect_shipping = 'no';                     # shipinfo → pd_collect_shipping_information
  $PnPSS2_pd_display_items = 'no';                        # easycart → pd_display_items

  # Amounts (Conversion.pdf Amount section)
  $PnPSS2_transaction_amount = sprintf('%.2f', ($pass_grand_total || 0) + 0);       # card-amount
  $PnPSS2_subtotal = sprintf('%.2f', ($pass_subtotal || 0) + 0);                    # subtotal
  $PnPSS2_shipping_amount = sprintf('%.2f', ($pass_final_shipping || 0) + 0);       # shipping
  $PnPSS2_tax_amount = sprintf('%.2f', ($pass_final_sales_tax || 0) + 0);           # tax

  # ipaddress → pt_ip_address
  $PnPSS2_ip_address = $ENV{'HTTP_X_FORWARDED_FOR'} || $ENV{'REMOTE_ADDR'} || '';
  $PnPSS2_ip_address =~ s/^\s+|\s+$//g;
  $PnPSS2_ip_address =~ s/,.*$//;

  if ($form_data{'card-fname'} || $form_data{'card-lname'}) {
    $form_data{'card-name'} = trim_join($form_data{'card-fname'}, $form_data{'card-lname'});
  }

  # Payment name: card_name → pt_payment_name; card_fname/lname → pt_payment_first/last_name
  $PnPSS2_payment_name = $form_data{'card-name'} || '';
  $PnPSS2_payment_first_name = $form_data{'card-fname'} || '';
  $PnPSS2_payment_last_name = $form_data{'card-lname'} || '';

  # Billing: card-* → pt_billing_* (Conversion.pdf Billing Address)
  $PnPSS2_billing_name = $form_data{'card-name'} || '';
  $PnPSS2_billing_first_name = $form_data{'card-fname'} || '';
  $PnPSS2_billing_last_name = $form_data{'card-lname'} || '';
  $PnPSS2_billing_company = $form_data{'card-company'} || $form_data{'company'} || '';
  $PnPSS2_billing_address_1 = $form_data{'card-address1'} || '';
  $PnPSS2_billing_address_2 = $form_data{'card-address2'} || '';
  $PnPSS2_billing_city = $form_data{'card-city'} || '';
  $PnPSS2_billing_state = $form_data{'card-state'} || '';
  $PnPSS2_billing_province = $form_data{'card-province'} || '';
  $PnPSS2_billing_postal_code = $form_data{'card-zip'} || '';
  $PnPSS2_billing_country = $form_data{'card-country'} || '';
  $PnPSS2_billing_phone = $form_data{'phone'} || '';
  $PnPSS2_billing_fax = $form_data{'fax'} || '';
  $PnPSS2_billing_email = $form_data{'email'} || '';

  # order-id → pt_order_classifier (NOT pt_order_id — that is the gateway response txn id)
  $PnPSS2_order_classifier = $INVOICE;

  # success-link → pb_success_url (include cart_id + gateway for CommerceCGI resume)
  $PnPSS2_success_url = $sc_order_script_url || '';
  if ($PnPSS2_success_url ne '') {
    my $sep = ($PnPSS2_success_url =~ /\?/) ? '&' : '?';
    $PnPSS2_success_url .= $sep . 'cart_id=' . $cart_id . '&gateway=PlugnPaySS2';
  }

  # customname#/customvalue# → pt_custom_name_# / pt_custom_value_#
  $PnPSS2_custom_name_1 = 'cart_id';
  $PnPSS2_custom_value_1 = $cart_id;
  $PnPSS2_custom_name_2 = 'expected_amount';
  $PnPSS2_custom_value_2 = $PnPSS2_transaction_amount;
  $PnPSS2_custom_name_3 = 'expected_account';
  $PnPSS2_custom_value_3 = $sc_gateway_publisher_name;

  # Outbound SS2 fields — only names from Smart Screens Conversion.pdf.
  # Hash values are Perl scalar names for the passthrough printer.
  $sc_passthrough_variables = {} unless ref($sc_passthrough_variables) eq 'HASH';
  %$sc_passthrough_variables = ();
  $sc_passthrough_form_data = {} unless ref($sc_passthrough_form_data) eq 'HASH';
  $sc_process_order_fields = {} unless ref($sc_process_order_fields) eq 'HASH';
  $sc_process_custom_order_fields = {} unless ref($sc_process_custom_order_fields) eq 'HASH';
  $sc_order_form_array = {} unless ref($sc_order_form_array) eq 'HASH';

  # Account / client
  $sc_passthrough_variables->{'pt_gateway_account'} = 'sc_gateway_publisher_name';              # publisher-name
  $sc_passthrough_variables->{'pt_client_identifier'} = 'PnPSS2_client_identifier';            # client
  $sc_passthrough_variables->{'pt_ip_address'} = 'PnPSS2_ip_address';                          # ipaddress
  $sc_passthrough_variables->{'pt_order_classifier'} = 'PnPSS2_order_classifier';              # order-id
  $sc_passthrough_variables->{'pt_account_code_1'} = 'cart_id';                               # acct_code

  # Amounts
  $sc_passthrough_variables->{'pt_transaction_amount'} = 'PnPSS2_transaction_amount';          # card-amount
  $sc_passthrough_variables->{'pt_currency'} = 'PnPSS2_currency';                              # currency
  $sc_passthrough_variables->{'pt_subtotal'} = 'PnPSS2_subtotal';                              # subtotal
  $sc_passthrough_variables->{'pt_shipping_amount'} = 'PnPSS2_shipping_amount';                # shipping
  $sc_passthrough_variables->{'pt_tax_amount'} = 'PnPSS2_tax_amount';                          # tax

  # Auth / transition / display
  $sc_passthrough_variables->{'pb_post_auth'} = 'PnPSS2_pb_post_auth';                      # authpostauth
  $sc_passthrough_variables->{'pb_transition_type'} = 'PnPSS2_pb_transition_type';            # transition_type
  $sc_passthrough_variables->{'pb_success_url'} = 'PnPSS2_success_url';                      # success-link
  $sc_passthrough_variables->{'pd_collect_shipping_information'} = 'PnPSS2_pd_collect_shipping'; # shipinfo
  $sc_passthrough_variables->{'pd_display_items'} = 'PnPSS2_pd_display_items';                # easycart

  # Payment name
  $sc_passthrough_variables->{'pt_payment_name'} = 'PnPSS2_payment_name';                     # card_name
  $sc_passthrough_variables->{'pt_payment_first_name'} = 'PnPSS2_payment_first_name';         # card_fname
  $sc_passthrough_variables->{'pt_payment_last_name'} = 'PnPSS2_payment_last_name';           # card_lname

  # Billing address
  $sc_passthrough_variables->{'pt_billing_name'} = 'PnPSS2_billing_name';                     # card-name
  $sc_passthrough_variables->{'pt_billing_first_name'} = 'PnPSS2_billing_first_name';         # card-fname
  $sc_passthrough_variables->{'pt_billing_last_name'} = 'PnPSS2_billing_last_name';           # card-lname
  $sc_passthrough_variables->{'pt_billing_company'} = 'PnPSS2_billing_company';               # card-company
  $sc_passthrough_variables->{'pt_billing_address_1'} = 'PnPSS2_billing_address_1';           # card-address1
  $sc_passthrough_variables->{'pt_billing_address_2'} = 'PnPSS2_billing_address_2';           # card-address2
  $sc_passthrough_variables->{'pt_billing_city'} = 'PnPSS2_billing_city';                     # card-city
  $sc_passthrough_variables->{'pt_billing_state'} = 'PnPSS2_billing_state';                   # card-state
  $sc_passthrough_variables->{'pt_billing_province'} = 'PnPSS2_billing_province';             # card-province
  $sc_passthrough_variables->{'pt_billing_postal_code'} = 'PnPSS2_billing_postal_code';       # card-zip
  $sc_passthrough_variables->{'pt_billing_country'} = 'PnPSS2_billing_country';               # card-country
  $sc_passthrough_variables->{'pt_billing_phone_number'} = 'PnPSS2_billing_phone';             # phone
  $sc_passthrough_variables->{'pt_billing_fax_number'} = 'PnPSS2_billing_fax';                # fax
  $sc_passthrough_variables->{'pt_billing_email_address'} = 'PnPSS2_billing_email';           # email

  # Custom echoed fields (customname# / customvalue#)
  $sc_passthrough_variables->{'pt_custom_name_1'} = 'PnPSS2_custom_name_1';
  $sc_passthrough_variables->{'pt_custom_value_1'} = 'PnPSS2_custom_value_1';
  $sc_passthrough_variables->{'pt_custom_name_2'} = 'PnPSS2_custom_name_2';
  $sc_passthrough_variables->{'pt_custom_value_2'} = 'PnPSS2_custom_value_2';
  $sc_passthrough_variables->{'pt_custom_name_3'} = 'PnPSS2_custom_name_3';
  $sc_passthrough_variables->{'pt_custom_value_3'} = 'PnPSS2_custom_value_3';

  $sc_order_form_array->{'Ecom_ShipTo_Postal_StateProv'} = 'Shipping Address State';
  $sc_order_form_array->{'upgradeShipping'} = 'Shipping Method';

  # Reset before push — gateway_prep can run more than once per request
  @sc_order_form_required_fields = ();
  push(@sc_order_form_required_fields, "Ecom_ShipTo_Postal_StateProv");
  push(@sc_order_form_required_fields, "upgradeShipping");

  if (!($form_data{'card-name'})) {
    $form_data{'card-name'} = trim_join($form_data{'card-fname'}, $form_data{'card-lname'});
  }
  if (!($form_data{'shipname'})) {
    $form_data{'shipname'} = $form_data{'card-name'};
  }

  # Template tokens → form_data keys (SS2 aliases filled in normalize_return_fields).
  $sc_process_order_fields->{'INVOICE'} = 'orderID';
  $sc_process_order_fields->{'cart_id'} = 'cart_id';
  $sc_process_order_fields->{'NAME'} = 'card-name';
  $sc_process_order_fields->{'ADDRESS'} = 'card-address1';
  $sc_process_order_fields->{'CITY'} = 'card-city';
  $sc_process_order_fields->{'STATE'} = 'card-state';
  $sc_process_order_fields->{'ZIP'} = 'card-zip';
  $sc_process_order_fields->{'COUNTRY'} = 'card-country';
  $sc_process_order_fields->{'PHONE'} = 'phone';
  $sc_process_order_fields->{'FAX'} = 'fax';
  $sc_process_order_fields->{'EMAIL'} = 'email';
  $sc_process_order_fields->{'SHIPNAME'} = 'shipname';
  $sc_process_order_fields->{'SHIPTOSTREET'} = 'address1';
  $sc_process_order_fields->{'SHIPTOCITY'} = 'city';
  $sc_process_order_fields->{'SHIPTOSTATE'} = 'state';
  $sc_process_order_fields->{'SHIPTOZIP'} = 'zip';
  $sc_process_order_fields->{'SHIPTOCOUNTRY'} = 'country';
  $sc_process_order_fields->{'SHIPTOPHONE'} = 'shipphone';
  $sc_process_order_fields->{'SHIPTOFAX'} = 'shipfax';
  $sc_process_order_fields->{'SHIPTOEMAIL'} = 'shipemail';
  $sc_process_order_fields->{'SUBTOTAL'} = 'subtotal';
  $sc_process_order_fields->{'SHIPPING'} = 'shipping';
  $sc_process_order_fields->{'SHIPMETHOD'} = 'shippingmethod';
  $sc_process_order_fields->{'SALESTAX'} = 'tax';
  $sc_process_order_fields->{'DISCOUNT'} = 'discount';
  $sc_process_order_fields->{'AMOUNT'} = 'card-amount';
  $sc_process_order_fields->{'METHOD'} = 'NULL';
  $sc_process_order_fields->{'EXPDATE'} = 'NULL';

  $sc_process_custom_order_fields->{'SHIPCOMPANY'} = 'shipcompany';
  $sc_process_custom_order_fields->{'COMPANY'} = 'company';
  $sc_process_custom_order_fields->{'RES'} = 'FinalStatus';
  $sc_process_custom_order_fields->{'RESCODE'} = 'resp-code';
  $sc_process_custom_order_fields->{'RESTEXT'} = 'MErrMsg';
  $sc_process_custom_order_fields->{'AVSCODE'} = 'avs-code';
  $sc_process_custom_order_fields->{'TRANSID'} = 'orderID';
  $sc_process_custom_order_fields->{'AUTHCODE'} = 'auth-code';
  $sc_process_custom_order_fields->{'CARDTYPE'} = 'card-type';
}

sub trim_join {
  my @parts = grep { defined $_ && $_ ne '' } @_;
  my $s = join(' ', @parts);
  $s =~ s/^\s+|\s+$//g;
  return $s;
}

###############################################################################
# Display the order form
###############################################################################

sub PlugnPaySS2_display_order_form {
  local ($line, $subtotal, $total_quantity, $total_measured_quantity);
  local ($text_of_cart, $hidden_fields_for_cart, $AllshipMethods);
  local ($shipKey, $shipMethod) = split(/\|/, $form_data{'upgradeShipping'});

  ($sec,$min,$hour,$mday,$mon,$year,$wday,$yday,$isdst) = localtime($time);
  $year += 1900;
  # $year = substr($year,2,2);

  $cc_year = $year;

  while ($cc_year <= ($year + 10)) {
    $cc_years .= "<option>$cc_year</option>\n";
    $cc_year++;
    #if ($cc_year < 10 && substr($cc_year,0,1) ne "0") {
    #  $cc_year = "0" . $cc_year;
    #}
  }

  open(SHIPPING, "$sc_log_file_directory_path/shipping.txt") || &errorcode(__FILE__, __LINE__, "$sc_log_file_directory_path/shipping.txt", "$!", "print", "FILE OPEN ERROR", "1");
  while (<SHIPPING>) {
    @ship_options = split(/\|/, $_);
    $AllshipMethods .= "<OPTION VALUE=\"$ship_options[0]|$ship_options[1]\">$ship_options[1]</OPTION>\n";
  }
  close (SHIPPING);

  &display_cart_table("orderform");

  for $i (1..6) {
    $letter_index = int(rand 994);
    $secret_images .= qq~<img src="image.cgi?i=$letter_index">~;
    $secret_letter = $rand_key[$letter_index];
    $secret_word .= $secret_letter;
  }

  $hidden_security_key = &hmac_hex($secret_word ."^",$encrypt_key);

  &PlugnPaySS2_load_user_lib;

  print qq~
    <!-- Start Orderform -->
    </FORM>
    <FORM METHOD="post" ACTION="$sc_order_script_url">
    <INPUT TYPE="hidden" NAME="page" VALUE="$form_data{'page'}">
    <INPUT TYPE="hidden" NAME="cart_id" VALUE="$cart_id">
    <INPUT TYPE="hidden" NAME="gateway" VALUE="PlugnPaySS2">

    <TABLE WIDTH="90%" BORDER="0">

    $PlugnPaySS2_order_form_top1
    $PlugnPaySS2_order_form_top2

    <tr>
      <TD ALIGN="CENTER">
        <p align="right"><FONT FACE="ARIAL" SIZE="2" COLOR="#000000"><b>Please select ship to STATE:&nbsp;</b></FONT></p>
      </TD>
      <TD ALIGN="RIGHT"><p align="left">
        <SELECT NAME="Ecom_ShipTo_Postal_StateProv" size="1">
        <OPTION>$form_data{'Ecom_ShipTo_Postal_StateProv'}</OPTION>
        <OPTION>AK</OPTION>
        <OPTION>AL</OPTION>
        <OPTION>AR</OPTION>
        <OPTION>AZ</OPTION>
        <OPTION>CA</OPTION>
        <OPTION>CO</OPTION>
        <OPTION>CT</OPTION>
        <OPTION>DC</OPTION>
        <OPTION>DE</OPTION>
        <OPTION>FL</OPTION>
        <OPTION>GA</OPTION>
        <OPTION>GU</OPTION>
        <OPTION>HI</OPTION>
        <OPTION>IA</OPTION>
        <OPTION>ID</OPTION>
        <OPTION>IL</OPTION>
        <OPTION>IN</OPTION>
        <OPTION>KS</OPTION>
        <OPTION>KY</OPTION>
        <OPTION>LA</OPTION>
        <OPTION>MA</OPTION>
        <OPTION>MD</OPTION>
        <OPTION>ME</OPTION>
        <OPTION>MI</OPTION>
        <OPTION>MN</OPTION>
        <OPTION>MO</OPTION>
        <OPTION>MS</OPTION>
        <OPTION>MT</OPTION>
        <OPTION>NC</OPTION>
        <OPTION>ND</OPTION>
        <OPTION>NE</OPTION>
        <OPTION>NH</OPTION>
        <OPTION>NJ</OPTION>
        <OPTION>NM</OPTION>
        <OPTION>NV</OPTION>
        <OPTION>NY</OPTION>
        <OPTION>OH</OPTION>
        <OPTION>OK</OPTION>
        <OPTION>OR</OPTION>
        <OPTION>PA</OPTION>
        <OPTION>PR</OPTION>
        <OPTION>RI</OPTION>
        <OPTION>SC</OPTION>
        <OPTION>SD</OPTION>
        <OPTION>TN</OPTION>
        <OPTION>TX</OPTION>
        <OPTION>UT</OPTION>
        <OPTION>VA</OPTION>
        <OPTION>VI</OPTION>
        <OPTION>VT</OPTION>
        <OPTION>WA</OPTION>
        <OPTION>WI</OPTION>
        <OPTION>WV</OPTION>
        <OPTION>WY</OPTION>
        </SELECT><font size="2" color="#FF0000" face="Arial">$form_data{'Ecom_ShipTo_Postal_StateProv_error'}</font>
        </p>
      </TD>
    </tr>
    <tr>
      <TD ALIGN="CENTER">
        <p align="right"><FONT FACE="ARIAL" SIZE="2" COLOR="#000000"><b>Select shipping method:&nbsp;</b></FONT></p>
      </TD>
      <TD ALIGN="RIGHT">
        <p align="left">

        <!-- Shipping Options (PlugnPaySS2-orderform.html-->
        <SELECT NAME="upgradeShipping" size="1">
        <OPTION VALUE="$form_data{'upgradeShipping'}">$shipMethod</OPTION>
        $AllshipMethods
        </select>
        <!-- End Shipping Options -->

        <font size="2" color="#FF0000" face="Arial">$form_data{'upgradeShipping_error'}</font>
        </p>
      </TD>
    </tr>

    <tr>
      <TD COLSPAN="2" ALIGN="CENTER">&nbsp;</TD>
    </tr>

    <TR>
      <TD valign="top">
        <p align="right"><font face="Arial" size="2"><b>Security Check:</b></font></p>
      </TD>

      <TD>
        <p>$secret_images
        <INPUT TYPE="hidden" NAME="hidden_security_key" VALUE="$hidden_security_key"></p>
        <p><font face="Arial">Enter the letters that you see above:
        <input type="text" name="security_key" size="20">&nbsp;&nbsp;<br>
        </font><font color="#FF0000" size="2" face="Arial">$form_data{'security_key_error'}</font>
        </p>
      </TD>
    </TR>

    <TR>
      <TD COLSPAN="2">
        <P align="center"></P>
      </TD>
    </TR>

    <TR>
      <TD COLSPAN="2">
        <p align="center"><INPUT TYPE=submit NAME = "submit_order_form_button"  VALUE = "Please Click Here To Continue">
      </TD>
    </TR>

    $PlugnPaySS2_order_form_bottom1
    $PlugnPaySS2_order_form_bottom2

    </TABLE>

    </center>
    </div>
    </CENTER>

    </FORM>
    <!-- End PlugnPaySS2 orderform -->
   ~;

   &StoreFooter("regular");

} # End of display_order_form

###############################################################################
# Print Submit Page where they verify the order
###############################################################################

sub PlugnPaySS2_printSubmitPage {

  &PlugnPaySS2_gateway_prep;
  &PlugnPaySS2_load_user_lib;

  if (!$sc_gateway_publisher_name) {
    &StoreHeader("Configuration Error","secure");
    print "<p>PlugnPay Smart Screens v2 is not configured. Please set the Gateway Account (PlugnPay Username) in CommerceCGI admin.</p>\n";
    &StoreFooter("secure");
    return;
  }

  print qq~
    </FORM>
    <FORM METHOD=POST ACTION=\"$PlugnPaySS2_form_action_url\">
    <!-- PlugnPay Smart Screens v2 (auth-only hosted checkout) -->
    <hr noshade size="1" color="#000000" width="90%">
    <INPUT TYPE = "hidden" NAME = "gateway" VALUE = "PlugnPaySS2">
  ~;

  while (my ($pass_key, $pass_value) = each(%$sc_passthrough_form_data)) {
    print "<INPUT TYPE=\"hidden\" NAME=$pass_key VALUE=\"$form_data{$pass_value}\">\n";
  }

  ($shipKey, $shipMethod) = split(/\|/, $form_data{'upgradeShipping'});

  while (my ($pass_key, $pass_value) = each(%$sc_passthrough_variables)) {
    my $val = ${$pass_value};
    $val = '' unless defined $val;
    # HTML-escape quotes in values for attribute safety
    $val =~ s/"/&quot;/g;
    print "<INPUT TYPE=\"hidden\" NAME=\"$pass_key\" VALUE=\"$val\">\n";
    $mypage =~ s/\{$pass_key\}/$val/g;
  }

  print qq~
    <!-- Start confirmation -->
    <div align="center">
    <center>
    <TABLE WIDTH="90%" CELLPADDING="2" CELLSPACING="0">
      <TR>
        <TD>&nbsp;</TD>
      </TR>

      <TR>
        <TD><FONT FACE="ARIAL" SIZE="2"><b>Please verify the above information and when you are confident
          that it is correct, click the 'Continue to SECURE ORDER FORM' button below.</b><br>
          <i>You will enter payment details on PlugnPay\'s secure Smart Screens page.
          This authorization is capture-later (settle in PlugnPay Admin).</i></FONT></TD>
      </TR>

      <TR>
        <TD>&nbsp;</TD>
      </TR>

      <TR>
        <TD COLSPAN=2><CENTER>
          <P><INPUT TYPE="HIDDEN" NAME="process_order" VALUE="yes">
          <br>&nbsp; <INPUT TYPE=SUBMIT VALUE="Continue to SECURE ORDER FORM">
          <P></CENTER></TD>
       </TR>
       </TABLE>
       </CENTER>
       </FONT>
       </center>
       </div>
      <!-- End confirmation -->
   ~;
}
###############################################################

sub PlugnPaySS2_processOrder {
  local($subtotal, $total_quantity, $total_measured_quantity, $text_of_cart,
       $required_fields_filled_in, $product, $quantity, $options,
        $text_of_confirm_email, $text_of_admin_email, $emailCCnum, $logCCnum);

  &PlugnPaySS2_normalize_return_fields;

  my $status = lc($form_data{'pi_response_status'} || $form_data{'FinalStatus'} || '');

  if ($status eq '') {
    &StoreHeader("Order Failed!","secure");
    print "<p>No payment response was received from PlugnPay Smart Screens v2.</p>\n";
    print "<p>Please use your browser back button and retry your order.</p>\n";
    &StoreFooter("secure");
    return;
  }

  if ($status eq "success") {
    # Basic return checks (aligned with ZenCart SS2 v1.0.1)
    my $returned_amount = sprintf('%.2f', ($form_data{'pt_transaction_amount'} || 0) + 0);
    my $expected_amount = &PlugnPaySS2_custom_value('expected_amount');
    if ($expected_amount ne '' && $returned_amount ne sprintf('%.2f', $expected_amount + 0)) {
      &StoreHeader("Order Failed!","secure");
      print "<p>Payment amount mismatch. The authorization was not accepted by the store.</p>\n";
      print "<p>Please contact the merchant before retrying.</p>\n";
      &StoreFooter("secure");
      return;
    }

    my $returned_account = $form_data{'pt_gateway_account'} || '';
    my $expected_account = &PlugnPaySS2_custom_value('expected_account');
    $expected_account = $sc_gateway_publisher_name if $expected_account eq '';
    if ($expected_account ne '' && $returned_account ne '' && lc($returned_account) ne lc($expected_account)) {
      &StoreHeader("Order Failed!","secure");
      print "<p>Payment gateway account mismatch. The authorization was not accepted by the store.</p>\n";
      &StoreFooter("secure");
      return;
    }

    my $returned_cart = &PlugnPaySS2_custom_value('cart_id');
    if ($returned_cart ne '' && $cart_id ne '' && $returned_cart ne $cart_id) {
      &StoreHeader("Order Failed!","secure");
      print "<p>Cart session mismatch on payment return.</p>\n";
      &StoreFooter("secure");
      return;
    }

    &PlugnPaySS2_gateway_prep;

    $orderDate = &get_date;

    if (-f "$sc_configuration_directory_path/pgp_user_lib.pl") {
      require "$sc_configuration_directory_path/pgp_user_lib.pl" || &errorcode(__FILE__, __LINE__, "$sc_configuration_directory_path/pgp_user_lib.pl", "$!", "die", "FILE REQUIRE ERROR", "8");
    }

    # Mask any returned card number (PCI) — ZenCart SS2 pattern
    my $raw_card = $form_data{'CARDNUM'} || $form_data{'pt_card_number'} || '';
    if ($sc_use_pgp =~ /yes/i) {
      $emailCCnum = $raw_card;
      $logCCnum = $raw_card;
    }
    else {
      if ($raw_card ne '') {
        my $last4 = substr($raw_card, -4);
        my $masked = ('X' x (length($raw_card) > 4 ? length($raw_card) - 4 : 0)) . $last4;
        $emailCCnum = $masked;
        $logCCnum = $masked;
        $form_data{'CARDNUM'} = $masked;
        $form_data{'pt_card_number'} = $masked;
      }
      else {
        $emailCCnum = 'XXXXXXXX';
        $logCCnum = 'XXXXXXXX';
      }
    }

    ##############################################################
    # Here we generate the html cart header code.
    ##############################################################

    $product_html       .= qq~<tr>~;
    $admin_product_html .= qq~<tr>~;

    $display_counter = 0;
    foreach (@sc_cart_display_fields) {
      if ($sc_cart_index_for_display[$display_counter] == $cart{"price"} ||
          $sc_cart_index_for_display[$display_counter] == $cart{"shipping"} ||
          $sc_cart_index_for_display[$display_counter] == $cart{"price_after_options"}) {
        $product_html .= qq~
          <td bgColor="#000080" align="right">
            <p align="right"><strong><font face="Arial" size="2" color="#FFFFFF">
            $_
            </font></strong>
          </td>
        ~;
      }
      else {
        $product_html .= qq~
          <td bgColor="#000080" align="left">
            <p align="left"><strong><font face="Arial" size="2" color="#FFFFFF">
            $_
            </font></strong>
          </td>
        ~;
      }
      $display_counter++;
    }

    $display_counter = 0;
    foreach (@sc_cart_display_fields) {
      if ($sc_cart_index_for_admin_email[$display_counter] == $cart{"price"} ||
          $sc_cart_index_for_admin_email[$display_counter] == $cart{"shipping"} ||
          $sc_cart_index_for_admin_email[$display_counter] == $cart{"price_after_options"})
      {
        $admin_product_html .= qq~
          <td bgColor="#000080" align="right">
            <p align="right"><strong><font face="Arial" size="2" color="#FFFFFF">
            $_
            </font></strong>
          </td>
        ~;
      }
      else {
        $admin_product_html .= qq~
          <td bgColor="#000080" align="left">
            <p align="left"><strong><font face="Arial" size="2" color="#FFFFFF">
            $_
            </font></strong>
          </td>
        ~;
      }
      $display_counter++;
    }

    $product_html       .= qq~</tr><tr>~;
    $admin_product_html .= qq~</tr><tr>~;

    ##############################################################
    # Open Cart to generate product information
    ##############################################################

    open (CART, "$sc_cart_path") || &errorcode(__FILE__, __LINE__, "$sc_cart_path", "$!", "print", "FILE OPEN ERROR", "0");
    while (<CART>) {
      $cartData++;
      @cart_fields   = split (/\|/, $_);

      $cart_fields[$cart{"price"}]               = &display_price(&format_price($cart_fields[$cart{"price"}]));
      $cart_fields[$cart{"shipping"}]            = &display_price(&format_price($cart_fields[$cart{"shipping"}]));
      $cart_fields[$cart{"price_after_options"}] = &display_price(&format_price($cart_fields[$cart{"price_after_options"}] * $cart_fields[$cart{"quantity"}]));

      ##############################################################
      # Generate the html version of products for customer email
      ##############################################################

      $admin_display_counter = 0;
      foreach $field (@sc_cart_index_for_display) {
        if ($field == $cart{"price"} || $field == $cart{"shipping"} || $field == $cart{"price_after_options"}) {
          $product_html .= qq~<td vAlign="top" align="right"><font face="Arial" size="2">$cart_fields[$field]</font></td>~;
        }
        elsif ($field == $cart{"options"}) {
          $cart_fields[$field]  =~ s/<br>/ /g;
          $product_html .= qq~</tr><tr><td></td><td vAlign="top" align="left" colspan="$field"><font face="Arial" size="2">$cart_fields[$field]</font></td></tr>~;
        }
        else {
           $product_html .= qq~<td vAlign="top" align="left"><font face="Arial" size="2">$cart_fields[$field]</font></td>~;
        }
        $admin_display_counter++;
      }

      ##############################################################
      # Generate the html version of products for admin email and log
      ##############################################################

      $display_counter = 0;
      foreach $field (@sc_cart_index_for_admin_html) {
        if ($field == $cart{"price"} || $field == $cart{"shipping"} || $field == $cart{"price_after_options"}) {
          $admin_product_html .= qq~<td vAlign="top" align="right"><font face="Arial" size="2">$cart_fields[$field]</font></td>~;
        }
        elsif ($field == $cart{"options"}) {
          $cart_fields[$field]  =~ s/<br>/ /g;
          $admin_product_html .= qq~</tr><tr><td></td><td vAlign="top" align="left" colspan="$field"><font face="Arial" size="2">$cart_fields[$field]</font></td></tr>~;
        }
        else {
          $admin_product_html .= qq~<td vAlign="top" align="left"><font face="Arial" size="2">$cart_fields[$field]</font></td>~;
        }
        $display_counter++;
      }

      ##############################################################
      # Generate the text version of products for customer email
      ##############################################################

      $d_counter = 0;
      foreach $field (@sc_cart_index_for_email) {
        if ($field == $cart{"price"} || $field == $cart{"shipping"} || $field == $cart{"price_after_options"}) {
          $product_text .= "$sc_cart_email_fields[$d_counter]\:      $cart_fields[$field]\n";
        }
        else {
          $product_text .= "$sc_cart_email_fields[$d_counter]\:      $cart_fields[$field]\n";
        }
        $d_counter++;
      }
      $product_text .= "\n";

      ##############################################################
      # Generate the text version of products for admin email and log
      ##############################################################

      $d_counter = 0;
      foreach $field (@sc_cart_index_for_admin_email) {
        if ($field == $cart{"price"} || $field == $cart{"shipping"} || $field == $cart{"price_after_options"}) {
          $admin_product_text .= "$sc_cart_display_admin_email[$d_counter]\:      $cart_fields[$field]\n";
        }
        else {
          $admin_product_text .= "$sc_cart_display_admin_email[$d_counter]\:      $cart_fields[$field]\n";
        }
        $d_counter++;
      }
      $admin_product_text .= "\n";
    }
    close(CART);

    $display_counter = $display_counter - 2;
    $admin_display_counter = $admin_display_counter - 2;

    if ($cartData) {
      open (EMAIL, "$sc_template_directory_path/email.txt") || &errorcode(__FILE__, __LINE__, "$sc_template_directory_path/email.txt", "$!", "print", "FILE OPEN ERROR", "0");
      while (<EMAIL>) { $text_of_confirm_email .= $_; }
      close (EMAIL);

      open (EMAIL, "$sc_template_directory_path/admin_email.txt") || &errorcode(__FILE__, __LINE__, "$sc_template_directory_path/admin_email.txt", "$!", "print", "FILE OPEN ERROR", "0");
      while (<EMAIL>) { $text_of_admin_email .= $_; }
      close (EMAIL);

      open (EMAIL, "$sc_template_directory_path/admin_log.txt") || &errorcode(__FILE__, __LINE__, "$sc_template_directory_path/admin_log.txt", "$!", "print", "FILE OPEN ERROR", "0");
      while (<EMAIL>) { $text_of_log .= $_; }
      close (EMAIL);

      while (my ($pass_key, $pass_value) = each(%$sc_process_order_fields)) {
        if ($pass_key eq 'SUBTOTAL' || $pass_key eq 'SHIPPING' || $pass_key eq 'SALESTAX' ||
            $pass_key eq 'DISCOUNT' || $pass_key eq 'AMOUNT') {
          $form_data{$pass_value} = &display_price(&format_price($form_data{$pass_value}));
        }

        $text_of_confirm_email =~ s/\{$pass_key\}/$form_data{$pass_value}/g;
        $text_of_admin_email   =~ s/\{$pass_key\}/$form_data{$pass_value}/g;
        $text_of_log           =~ s/\{$pass_key\}/$form_data{$pass_value}/g;
      }

      while (my ($pass_key, $pass_value) = each(%$sc_process_custom_order_fields)) {
        $text_of_admin_email   .= "$pass_key\: $form_data{$pass_value}\n";
        $text_of_log           .= "$pass_key\: $form_data{$pass_value}\n";
      }

      $text_of_confirm_email =~ s/\{product_text\}/$product_text/g;
      $text_of_confirm_email =~ s/\{product_html\}/$product_html/g;
      $text_of_confirm_email =~ s/\{colSpan\}/$display_counter/g;
      $text_of_confirm_email =~ s/\{date\}/$orderDate/g;

      $text_of_admin_email   =~ s/\{product_text\}/$admin_product_text/g;
      $text_of_admin_email   =~ s/\{product_html\}/$admin_product_html/g;
      $text_of_admin_email   =~ s/\{colSpan\}/$d_counter/g;
      $text_of_admin_email   =~ s/\{date\}/$orderDate/g;
      $text_of_admin_email   =~ s/\{emailCCnum\}/$emailCCnum/g;

      $text_of_log           =~ s/\{product_text\}/$admin_product_text/g;
      $text_of_log           =~ s/\{product_html\}/$admin_product_html/g;
      $text_of_log           =~ s/\{colSpan\}/$d_counter/g;
      $text_of_log           =~ s/\{date\}/$orderDate/g;
      $text_of_log           =~ s/\{logCCnum\}/$logCCnum/g;

      if ($sc_use_pgp =~ /yes/i) {
        require "$sc_library_directory_path/pgp_lib.pl" ||
        &errorcode(__FILE__, __LINE__, "$pgp_temp_folder/pgp_lib.pl", "$!", "die", "FILE REQUIRE ERROR", "8");

        $text_of_log = &make_pgp_file($text_of_log, "$sc_log_file_directory_path/$$.pgp");
        $text_of_log = "\n" . $text_of_log . "\n";

        $text_of_admin_email = &make_pgp_file($text_of_admin_email, "$pgp_temp_folder/$$.pgp");
        $text_of_admin_email = "\n" . $text_of_admin_email . "\n";
      }

      if ($sc_send_order_to_email =~ /yes/i) {
        if (!($sc_mail_lib_was_loaded =~ /yes/i)) {
          require "$sc_mail_lib_path" || &errorcode(__FILE__, __LINE__, "$sc_mail_lib_path", "$!", "die", "FILE REQUIRE ERROR", "8");
        }

        &send_mail($form_data{'email'}, $sc_order_email, "Commerce.cgi Order: $form_data{'USER5'}",$text_of_admin_email);

        if ($sc_order_email_two) {
          &send_mail($form_data{'email'}, $sc_order_email_two, "Commerce.cgi Order: $form_data{'INVOICE'}",$text_of_admin_email);
        }

        if ($sc_order_email_three) {
          &send_mail($form_data{'email'}, $sc_order_email_three, "Commerce.cgi Order: $form_data{'INVOICE'}",$form_data{'card-amount'});
        }
      }

      $log_invoice = $form_data{'orderID'};
      $log_invoice =~ /([0-9]+)/;
      $log_invoice = $1;

      open (ORDERLOG, "+>>$sc_order_directory_path/$log_invoice") || &errorcode(__FILE__, __LINE__, "INVOICE $log_invoice", "$!", "print", "ERROR SAVING ORDER TO SERVER", "4");
      print ORDERLOG $text_of_log;
      close (ORDERLOG);

      chmod ($new_cart_permissions, "$sc_order_directory_path/$log_invoice");

      if (!($sc_mail_lib_was_loaded =~ /yes/i)) {
        require "$sc_mail_lib_path" || &errorcode(__FILE__, __LINE__, "$sc_mail_lib_path", "$!", "die", "FILE REQUIRE ERROR", "8");
      }

      &send_mail($sc_admin_email, $form_data{'email'}, "Thank you for your order!", "$text_of_confirm_email");

      # This empties the cart after the order is successful

      open (CART, ">$sc_cart_path") || &errorcode(__FILE__, __LINE__, "$sc_cart_path", "$!", "print", "FILE OPEN ERROR: ERROR CLEARING SHOPPING CART!", "0");
      close (CART);
      unlink $sc_cart_path;
    }

    # First, we output the header of
    # the processing of the order

    &StoreHeader("Thank you for your order","secure");

    open (THANKYOU, "$sc_template_directory_path/thankyou.txt") || &errorcode(__FILE__, __LINE__, "$sc_template_directory_path/thankyou.txt", "$!", "print", "FILE OPEN ERROR", "0");
    while (<THANKYOU>) {
      $thankyou_page .= $_;
    }
    close (THANKYOU);

    $thankyou_page =~ s/\{scriptURL\}/$sc_store_url/g;

    while (my ($pass_key, $pass_value) = each(%$sc_process_order_fields)) {
      $thankyou_page =~ s/\{$pass_key\}/$form_data{$pass_value}/g;
    }

    # Auth-only note (ZenCart SS2 parity)
    print $thankyou_page;
    print "<p><font face=\"Arial\" size=\"2\"><i>Payment was authorized only (not captured). ";
    print "Settlement / capture is performed in PlugnPay Merchant Admin. ";
    print "AUTH: $form_data{'auth-code'} &nbsp; TransID: $form_data{'orderID'}</i></font></p>\n";

    # and the footer is printed

    &StoreFooter("secure");
  }
  else {
    &StoreHeader("Order Failed!","secure");

    my $err = $form_data{'MErrMsg'} || $form_data{'pi_error_message'} || '';
    my $code = $form_data{'resp-code'} || $form_data{'pi_response_code'} || '';
    print "<p>$status";
    print " \- $code" if $code ne '';
    print ") $err" if $err ne '';
    print "</p>\n";

    if ($status =~ /badcard|fraud/) {
      $message = "There was a problem with your order. Please use your browser back button and try a different payment method or card.<BR><BR>";
    }
    else {
      $message = "<p>There was an internal error while processing your order!</p><p>Please use your browser back button and retry your order</p>";
    }

    print "$message";

    &StoreFooter("secure");
  }
} # End of process_order_form

#################################################################

1;
