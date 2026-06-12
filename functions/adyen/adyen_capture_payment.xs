function "adyen_capture_payment" {
  description = "Capture a previously authorised Adyen payment, in full or partially"
  input {
    text psp_reference { description = "The pspReference of the authorised payment to capture" }
    text currency { description = "Three-character ISO currency code, e.g. USD" }
    int amount_value { description = "Amount to capture in minor units (e.g. 1000 = $10.00)" }
    text reference? { description = "Your merchant reference for this capture request" }
  }
  stack {
    var $params {
      value = {
        merchantAccount: $env.ADYEN_MERCHANT_ACCOUNT,
        amount: {
          currency: $input.currency,
          value: $input.amount_value
        }
      }
    }

    var.update $params { value = $params|set_ifnotnull:"reference":$input.reference }

    api.request {
      url = $env.ADYEN_CHECKOUT_URL ~ "/payments/" ~ $input.psp_reference ~ "/captures"
      method = "POST"
      headers = ["X-API-Key: " ~ $env.ADYEN_API_KEY, "Content-Type: application/json"]
      params = $params
      mock = {
        "captures payment": { response: { status: 201, result: { pspReference: "8825560777324456", paymentPspReference: "8835560777324123", status: "received", amount: { currency: "USD", value: 1000 }, merchantAccount: "MyMerchantAccount" } } }
      }
    } as $api_result

    precondition (($api_result.response.status >= 200) && ($api_result.response.status < 300)) {
      error_type = "standard"
      error = "Adyen API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "captures payment" {
    input = { psp_reference: "8835560777324123", currency: "USD", amount_value: 1000, reference: "capture-12345" }
    expect.to_not_be_null ($response.pspReference)
    expect.to_not_be_null ($response.status)
  }
}
