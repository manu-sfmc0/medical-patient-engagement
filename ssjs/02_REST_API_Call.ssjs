<script runat="server" language="javascript">
/* ==============================================================================
   Script: REST_API_Call.ssjs
   Purpose: Demonstrates making an authenticated REST API call to the SFMC
            Platform REST API — in this case, retrieving a patient's data
            extension row count via the Data/v1 REST endpoint. Uses the OAuth
            token pattern from 01_OAuth_Authentication.ssjs.
   ============================================================================== */

Platform.Load("core", "1.1.1");

/* --------------------------------------------------------------------------
   Utility: callRestApi(endpoint, method, accessToken, payload)
   Generic wrapper for authenticated REST calls against the SFMC REST API.
   Returns: { success: Boolean, statusCode: Number, body: Object, error: String }
   -------------------------------------------------------------------------- */
function callRestApi(endpoint, method, accessToken, payload) {

  var result = { success: false, statusCode: null, body: null, error: null };

  try {

    var headerNames  = ["Authorization", "Content-Type"];
    var headerValues = ["Bearer " + accessToken, "application/json"];
    var response;

    if (method == "GET") {
      response = HTTP.Get(endpoint, headerNames, headerValues);
    } else if (method == "POST") {
      response = HTTP.Post(endpoint, "application/json", Stringify(payload), headerNames, headerValues);
    } else if (method == "PATCH" || method == "PUT" || method == "DELETE") {
      /* Platform.Function.HttpRequest supports additional verbs beyond HTTP.Post/Get */
      response = Platform.Function.HttpRequest(
        endpoint, method, null, "application/json", Stringify(payload), headerNames, headerValues
      );
    } else {
      result.error = "Unsupported HTTP method: " + method;
      return result;
    }

    result.statusCode = response.StatusCode;

    if (response.StatusCode >= 200 && response.StatusCode < 300) {
      result.success = true;
      result.body    = Platform.Function.ParseJSON(response.Response[0]);
    } else {
      result.error = "Non-success status code returned: " + response.StatusCode +
        " | Body: " + response.Response[0];
    }

  } catch (ex) {
    result.error = "Exception during REST API call: " + Stringify(ex);
  }

  return result;
}

/* --------------------------------------------------------------------------
   Example usage: query the Vaccination_Records data extension row count
   via the SFMC Data REST API (fictional customer key used for illustration).
   -------------------------------------------------------------------------- */
var accessToken   = "FICTIONAL_ACCESS_TOKEN_FROM_OAUTH_STEP"; // in production, output of getAccessToken()
var subDomain     = "mc-fictional-subdomain";
var deCustomerKey = "VACCINATION_RECORDS_DE";

var endpointUrl = "https://" + subDomain +
  ".rest.marketingcloudapis.com/data/v1/customobjectdata/key/" + deCustomerKey + "/rowset";

var apiResult = callRestApi(endpointUrl, "GET", accessToken, null);

if (apiResult.success) {
  Write("Successfully retrieved Vaccination_Records rowset. Row count: " +
    (apiResult.body && apiResult.body.count ? apiResult.body.count : "unknown"));
} else {
  Write("REST API call failed: " + apiResult.error);
}

</script>
