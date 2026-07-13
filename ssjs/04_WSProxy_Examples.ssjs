<script runat="server" language="javascript">
/* ==============================================================================
   Script: WSProxy_Examples.ssjs
   Purpose: Demonstrates using the legacy SOAP-based WSProxy object for
            operations not always convenient via DataExtension.Init(), such as
            retrieving Data Extension row data with complex filter logic, and
            performing a Subscriber-level update (SOAP Retrieve/Update/Create).
   Notes: WSProxy remains widely used in production SFMC implementations
          alongside the newer core DE methods, particularly for Subscriber
          and TriggeredSend operations.
   ============================================================================== */

Platform.Load("core", "1.1.1");

/* --------------------------------------------------------------------------
   Example 1: Retrieve rows from Appointment_Schedule using WSProxy with a
   SimpleFilterPart (equivalent to a WHERE PatientID = 'x' AND AppointmentStatus = 'y').
   -------------------------------------------------------------------------- */
function retrieveAppointmentsViaWSProxy(patientId) {

  try {
    var proxy = new Script.Util.WSProxy();

    var cols = ["AppointmentID", "AppointmentType", "AppointmentDate", "AppointmentStatus", "ProviderName"];

    var filterPatient = {
      Property: "PatientID",
      SimpleOperator: "equals",
      Value: patientId
    };

    var filterStatus = {
      Property: "AppointmentStatus",
      SimpleOperator: "equals",
      Value: "Scheduled"
    };

    var complexFilter = {
      LeftOperand: filterPatient,
      LogicalOperator: "AND",
      RightOperand: filterStatus
    };

    var retrieveRequest = {
      ObjectType: "DataExtensionObject[Appointment_Schedule]",
      Properties: cols,
      Filter: complexFilter
    };

    var retrieveResponse = proxy.retrieve(
      retrieveRequest.ObjectType,
      retrieveRequest.Properties,
      retrieveRequest.Filter
    );

    if (retrieveResponse && retrieveResponse.Results) {
      return { success: true, results: retrieveResponse.Results };
    } else {
      return { success: false, error: "No results returned from WSProxy retrieve." };
    }

  } catch (ex) {
    return { success: false, error: "retrieveAppointmentsViaWSProxy failed: " + Stringify(ex) };
  }
}

/* --------------------------------------------------------------------------
   Example 2: Create a TriggeredSend definition send via WSProxy — used when
   a transactional email (e.g., Appointment Confirmation) needs to be fired
   programmatically outside of Automation Studio's standard send flow.
   -------------------------------------------------------------------------- */
function sendTriggeredEmailViaWSProxy(triggeredSendKey, subscriberKey, emailAddress, attributes) {

  try {
    var proxy = new Script.Util.WSProxy();

    var triggeredSendDefinition = {
      CustomerKey: triggeredSendKey
    };

    var subscriber = {
      EmailAddress: emailAddress,
      SubscriberKey: subscriberKey,
      Attributes: attributes // Array of { Name: ..., Value: ... } objects
    };

    var triggeredSend = {
      TriggeredSendDefinition: triggeredSendDefinition,
      Subscribers: [subscriber]
    };

    var createResponse = proxy.createItem("TriggeredSend", triggeredSend);

    if (createResponse && createResponse.StatusCode == "OK") {
      return { success: true, response: createResponse };
    } else {
      return { success: false, error: "TriggeredSend create did not return OK status.", response: createResponse };
    }

  } catch (ex) {
    return { success: false, error: "sendTriggeredEmailViaWSProxy failed: " + Stringify(ex) };
  }
}

/* --------------------------------------------------------------------------
   Example usage
   -------------------------------------------------------------------------- */
var apptResult = retrieveAppointmentsViaWSProxy("PT-000001");
Write("WSProxy retrieve result: " + Stringify(apptResult) + "<br>");

var attributeList = [
  { Name: "FirstName", Value: "Jordan" },
  { Name: "AppointmentDate", Value: "2026-07-20T09:00:00" }
];

var sendResult = sendTriggeredEmailViaWSProxy(
  "APPOINTMENT_CONFIRMATION_TSD",
  "PT-000001",
  "patient.sample@example.com",
  attributeList
);
Write("WSProxy triggered send result: " + Stringify(sendResult) + "<br>");

</script>
