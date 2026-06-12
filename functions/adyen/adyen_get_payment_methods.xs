function "adyen_get_payment_methods" {
  description = "Get the list of available payment methods for a transaction from Adyen Checkout"
  input {
    text currency? { description = "Three-character ISO currency code, e.g. USD. Required together with amount_value." }
    int amount_value? { description = "Amount in minor units (e.g. 1000 = $10.00). Required together with currency." }
    text country_code? { description = "Shopper country code, e.g. US, NL" }
    text channel? { description = "Platform channel: Web, iOS, or Android" }
  }
  stack {
    var $params {
      value = {
        merchantAccount: $env.ADYEN_MERCHANT_ACCOUNT
      }
    }

    conditional {
      if (($input.currency != null) && ($input.amount_value != null)) {
        var.update $params { value = $params|set:"amount":{ currency: $input.currency, value: $input.amount_value } }
      }
    }

    var.update $params { value = $params|set_ifnotnull:"countryCode":$input.country_code }
    var.update $params { value = $params|set_ifnotnull:"channel":$input.channel }

    api.request {
      url = $env.ADYEN_CHECKOUT_URL ~ "/paymentMethods"
      method = "POST"
      headers = ["X-API-Key: " ~ $env.ADYEN_API_KEY, "Content-Type: application/json"]
      params = $params
      mock = {
        "returns payment methods": { response: { status: 200, result: { paymentMethods: [{ type: "scheme", name: "Cards", brands: ["visa", "mc", "amex"] }, { type: "ideal", name: "iDEAL" }] } } }
      }
    } as $api_result

    precondition (($api_result.response.status >= 200) && ($api_result.response.status < 300)) {
      error_type = "standard"
      error = "Adyen API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "returns payment methods" {
    input = { currency: "USD", amount_value: 1000, country_code: "US", channel: "Web" }
    expect.to_not_be_null ($response.paymentMethods)
  }
}
