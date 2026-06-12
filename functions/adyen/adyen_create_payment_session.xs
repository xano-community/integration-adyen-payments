function "adyen_create_payment_session" {
  description = "Create an Adyen Checkout payment session for use with Drop-in or Components"
  input {
    text currency { description = "Three-character ISO currency code, e.g. USD" }
    int amount_value { description = "Amount in minor units (e.g. 1000 = $10.00)" }
    text reference { description = "Your unique merchant reference for this payment" }
    text return_url { description = "URL the shopper is redirected to after completing the payment" }
    text country_code? { description = "Shopper country code, e.g. US, NL" }
  }
  stack {
    var $params {
      value = {
        merchantAccount: $env.ADYEN_MERCHANT_ACCOUNT,
        amount: {
          currency: $input.currency,
          value: $input.amount_value
        },
        reference: $input.reference,
        returnUrl: $input.return_url
      }
    }

    var.update $params { value = $params|set_ifnotnull:"countryCode":$input.country_code }

    api.request {
      url = $env.ADYEN_CHECKOUT_URL ~ "/sessions"
      method = "POST"
      headers = ["X-API-Key: " ~ $env.ADYEN_API_KEY, "Content-Type: application/json"]
      params = $params
      mock = {
        "creates session": { response: { status: 201, result: { id: "CS453F6A8A85DF4D8C", sessionData: "Ab02b4c0!BQABAg...", amount: { currency: "USD", value: 1000 }, reference: "order-12345", returnUrl: "https://example.com/return", expiresAt: "2026-06-12T13:00:00Z", merchantAccount: "MyMerchantAccount" } } }
      }
    } as $api_result

    precondition (($api_result.response.status >= 200) && ($api_result.response.status < 300)) {
      error_type = "standard"
      error = "Adyen API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "creates session" {
    input = { currency: "USD", amount_value: 1000, reference: "order-12345", return_url: "https://example.com/return", country_code: "US" }
    expect.to_not_be_null ($response.id)
    expect.to_not_be_null ($response.sessionData)
  }
}
