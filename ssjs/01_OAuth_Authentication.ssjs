<script runat="server" language="javascript">
/* ==============================================================================
   Script: OAuth_Authentication.ssjs
   Purpose: Demonstrates obtaining an OAuth 2.0 access token from SFMC's
            Server-to-Server API integration (Installed Package) for use in
            subsequent REST API calls (see 02_REST_API_Call.ssjs).
   Notes:   Client ID/Secret/Tenant Subdomain are fictional placeholders that
            would be stored securely (e.g., in a config Data Extension or
            Azure Key Vault reference) rather than hardcoded in production.
   ============================================================================== */

Platform.Load("core", "1.1.1");

/* --------------------------------------------------------------------------
   Utility: getAccessToken()
   Requests a fresh OAuth token using the client_credentials grant type.
   Returns an object: { success: Boolean, token: String, expiresIn: Number, error: String }
   -------------------------------------------------------------------------- */
function getAccessToken() {

  var result = { success: false, token: null, expiresIn: null, error: null };

  try {

    /* Fictional tenant-specific auth endpoint and credentials.
       In production these values come from Setup > Apps > Installed Packages. */
    var authBaseUrl   = "https://mc-fictional-subdomain.auth.marketingcloudapis.com/v2/token";
    var clientId      = "ffff0000-fict-ional-clie-nt00000001"; // placeholder fictional Client ID
    var clientSecret  = "FICTIONAL_CLIENT_SECRET_DO_NOT_USE";  // placeholder fictional Client Secret
    var accountMid    = "510000000"; // fictional Business Unit MID

    var requestBody = {
      grant_type: "client_credentials",
      client_id: clientId,
      client_secret: clientSecret,
      account_id: accountMid
    };

    /* HTTP.Post() sends the token request. Content-Type must be application/json. */
    var headerNames  = ["Content-Type"];
    var headerValues = ["application/json"];

    var response = HTTP.Post(
      authBaseUrl,
      "application/json",
      Stringify(requestBody),
      headerNames,
      headerValues
    );

    /* Defensive check: verify we received an HTTP 200 before parsing the body */
    if (response && response.StatusCode == 200) {
      var responseBody = Platform.Function.ParseJSON(response.Response[0]);

      if (responseBody && responseBody.access_token) {
        result.success   = true;
        result.token      = responseBody.access_token;
        result.expiresIn   = responseBody.expires_in;
      } else {
        result.error = "Token response did not contain access_token.";
      }
    } else {
      result.error = "Non-200 response from auth endpoint. Status: " +
        (response ? response.StatusCode : "No response object");
    }

  } catch (ex) {
    /* Catch-all to prevent an unhandled exception from crashing the CloudPage/script activity */
    result.error = "Exception during OAuth token request: " + Stringify(ex);
  }

  return result;
}

/* --------------------------------------------------------------------------
   Example usage: retrieve a token and make it available for downstream calls.
   -------------------------------------------------------------------------- */
var tokenResult = getAccessToken();

if (tokenResult.success) {
  Write("Access token acquired successfully. Expires in " + tokenResult.expiresIn + " seconds.");
  // Downstream REST calls would use: "Bearer " + tokenResult.token
} else {
  Write("Failed to acquire access token: " + tokenResult.error);
  // In production: write to an Error_Log Data Extension via InsertDE (see 06_Logging_And_Error_Handling.ssjs)
}

</script>
