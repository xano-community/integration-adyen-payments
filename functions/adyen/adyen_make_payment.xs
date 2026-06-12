function "adyen_make_payment" {
  description = "Submit a payment to Adyen Checkout using an encrypted payment method"
  input {
    text currency { description = "Three-character ISO currency code, e.g. USD" }
    int amount_value { description = "Amount in minor units (e.g. 1000 = $10.00)" }
    text reference { description = "Your unique merchant reference for this payment" }
    json payment_method { description = "Payment method object (e.g. encrypted card data from the client) to charge" }
    text return_url { description = "URL the shopper is redirected to after redirect-based payment flows" }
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
        paymentMethod: $input.payment_method,
        returnUrl: $input.return_url
      }
    }

    api.request {
      url = $env.ADYEN_CHECKOUT_URL ~ "/payments"
      method = "POST"
      headers = ["X-API-Key: " ~ $env.ADYEN_API_KEY, "Content-Type: application/json"]
      params = $params
      mock = {
        "authorises payment": { response: { status: 200, result: { pspReference: "8835560777324123", resultCode: "Authorised", merchantReference: "order-12345", amount: { currency: "USD", value: 1000 } } } }
      }
    } as $api_result

    precondition (($api_result.response.status >= 200) && ($api_result.response.status < 300)) {
      error_type = "standard"
      error = "Adyen API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "authorises payment" {
    input = { currency: "USD", amount_value: 1000, reference: "order-12345", payment_method: { type: "scheme", encryptedCardNumber: "test_4111...", encryptedExpiryMonth: "test_03", encryptedExpiryYear: "test_2030", encryptedSecurityCode: "test_737" }, return_url: "https://example.com/return" }
    expect.to_not_be_null ($response.pspReference)
    expect.to_not_be_null ($response.resultCode)
  }
}
