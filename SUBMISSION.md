# Submission

# Submission

- **Name:** Prasanna Viswa
- **Email address : prasannaviswa2004@gmail.com
- **Date and time you received the assignment email (IST):** Assignment window:I had received my mail on 2nd December - 4PM
- **Date and time submitted (IST):** 3 December 2026, 11:21 PM IST 
- **Repository link:** https://github.com/prasannaviswa22/pse-support-lab-round3
- **Total time spent (real time):** Approximately 8 hours 22 minutes 
- **Contact rule: yes

> Replies below are drafts written on the **exercise clock** (Monday 7 December 2026, Asia/Dubai). Keep your real time in the time log at the end. Put screenshots, log excerpts and query output in `evidence/` and link to them.

> **Required:** the Acknowledgement and Priority sections for **all five** items, and the full write-up (investigation log onwards) for **at least three** items of your choice. For an item you did not fully investigate, replace the remaining sections with "Not investigated — what I would check next: …".

- **Items I fully investigated, and why I chose them:**

I selected Al Sabah Fuel, Zahra Medical and Sidr Cafe for detailed investigation because the supplied replay data, database records and source code provided enough evidence to identify specific validation or submission behaviour.

I also performed initial checks for Falcon Builders and the API restart alert. However, the available evidence was insufficient to confirm their original production root causes. I have documented the checks performed and the additional evidence required rather than making unsupported conclusions.

## Incident 1 — `inbox/01-falcon-builders-upload-stuck.md`

### Acknowledgement
Sent at (exercise clock): Monday 7 December 2026, 03:15 PM

Reply:

Hello Imran,

Thank you for reporting the issue with your November invoice upload. I understand the urgency, especially with month-end processing, and the concern about duplicate invoices after multiple upload attempts.

I will investigate the upload history and invoice statuses to identify which invoices were successfully processed and which ones may need further attention.

Please avoid uploading the same file again until the existing records have been reconciled. I will provide an update once the investigation confirms the status of the invoices.

Regards,
Support Engineering

> …

### Priority and justification

Priority: P2 – High.

Why: The customer reports that a monthly invoice upload is stuck in Processing, repeated attempts have resulted in duplicate-document warnings, and they cannot confidently determine which invoices were processed. This affects an important business workflow and creates a risk of duplicate submissions. However, there is no confirmed evidence of a complete platform outage or wider customer impact.

SLA deadlines I am working to (proposed targets):

First response: Within 1 hour.

Next update: Within 2 hours.

Resolution target: Within 1 business day, subject to identifying the original import and reconciling invoice statuses.

### Investigation log

Time (exercise clock)

What I checked / did

What I found

03:20 PM

Reviewed the customer incident and upload symptoms.

Customer reports repeated upload attempts, Processing status and duplicate-document warnings.

03:30 PM

Reviewed the supplied Falcon Builders sample file and replay results.

Replay import 614d251b-a223-4e8e-8dfa-062f28d0ad77 contained 600 rows and generated 8 invoices.

03:40 PM

Checked replay import status and invoice records.

The replay import completed and all 8 replay invoices were Accepted. These are replay records, not proof of the original production upload status.

03:50 PM

Reviewed upload and retry implementation.

Upload handling and retry logic are separate operations. Retry eligibility is restricted to particular invoice statuses.

04:00 PM

Reviewed duplicate detection logic.

Existing non-rejected invoices with the same seller and invoice number can be treated as duplicates.

04:10 PM

Compared the available evidence with the original customer report.

The original production import ID and the exact state of the customer's three attempts were not available.

### Root cause

- **What happened:**
- **Where** (component, `file:line`):
- **Why it happens:**
- **Evidence** (Grafana panels or queries, log lines, database queries, code references — link to `evidence/`):
- **Confidence and open questions:**

### Customer resolution reply OR escalation note

Not investigated — what I would check next:

The supplied evidence is insufficient to establish the root cause of the original Falcon Builders production upload problem. The replay completed successfully, but it does not prove that the customer's original upload completed or that the original invoices were delivered.

Next checks:

Retrieve the original production import IDs and timestamps for all three upload attempts.

Query the import and invoice tables using the Falcon Builders seller ID and November invoice numbers.

Compare invoice numbers across attempts to identify duplicates and determine which records are accepted, rejected, failed or still processing.

Review application and worker logs around the original upload timestamps.

Check whether the error page was caused by an API, worker, database or frontend failure.

Confirm whether the original invoices were delivered to the ASP before recommending any retry.

Relevant code reviewed:

httpapi/httpapi.go:121–162 — upload endpoint and import creation.

httpapi/httpapi.go:221–234 — retry endpoint.

store/store.go:296–306 — existing invoice status lookup.

store/store.go:367–374 — retryable invoice status selection.

validate/validate.go:66–92 — duplicate invoice validation.

importer/importer.go:37–50 — import processing and file-reading behaviour.

importer/importer.go:98–126 — invoice validation, completion and submission enqueueing.

Evidence:

evidence/logs/falcon-import-code.txt

evidence/logs/submission-lifecycle-code.txt

evidence/sql/falcon-import-output.txt

Confidence and open questions: Medium confidence in the explanation of the application's upload and retry flow; low confidence in the original production incident root cause. The original import records, request logs and ASP delivery statuses are still required.



### Workaround offered

Do not repeatedly upload the same file.

Keep the original file and the document numbers for reconciliation.

Wait for confirmation of existing invoice statuses before submitting any missing invoices.

If a partial upload is confirmed, prepare a file containing only invoices verified as not previously processed.
### Prevention ideas

Provide an invoice-level upload summary showing accepted, rejected, failed and pending records.

Make upload processing idempotent so repeated requests cannot create duplicate submissions.

Improve error handling and user-facing messages when an upload fails.

Provide a clear import history with timestamps and downloadable results.

Add monitoring for imports remaining in Processing beyond the expected duration.

## Incident 2 — `inbox/02-alert-api-restarted-harbour-view.md`

### Acknowledgement
Sent at (exercise clock): Monday 7 December 2026, 4:20 PM

Sent to: Support On-call / Meera Pillai.

Reply:

Hello Team,

Acknowledged. I understand that the API restart alert and reported 502 errors are affecting customer uploads, with invoices remaining in Validated status.

I will review the container health, restart information, application logs and available service status. I will also check whether the current API health status indicates recovery.

Since this is a production-impacting alert, I recommend keeping the platform/on-call engineering team involved while the restart cause is investigated.

I will share the findings and any confirmed impact as soon as possible.

Regards,
Support Engineering

> …

### Priority and justification

Priority: P1 – Critical, provisional.

Why: The incident involves repeated API restarts, customer-reported 502 errors and invoices not progressing beyond Validated. This potentially affects a critical production workflow and the upcoming Harbour View go-live. The priority is provisional because the available evidence does not establish whether the issue is still ongoing or how many customers are affected.

SLA deadlines I am working to (proposed targets):

First response: Within 15 minutes.

Next update: Within 30 minutes.

Resolution target: Restore service or establish a mitigation as soon as possible, with continuous updates until stable

### Investigation log
Time (exercise clock)

What I checked / did

What I found

04:30 PM

Reviewed the Grafana alert and customer impact description.

Alert reports three API restarts within 15 minutes. Customers report intermittent 502 errors and invoices remaining Validated.

04:40 PM

Checked Docker Compose container status.

API container was Up and healthy at the time of inspection.

04:50 PM

Inspected API container restart metadata.

RestartCount was 2. The current container had started at 2026-12-03T14:11:40.547444007Z; the previous process exited with code 0.

05:00 PM

Checked container state and OOM information.

OOMKilled=false; no Docker state error was reported.

05:10 PM

Reviewed API logs.

The supplied logs did not contain a confirmed fatal error, panic, shutdown cause or 502 response explaining the restarts.

05:20 PM

Checked container health-check configuration and recent results.

The API health check was passing, with recent /healthz checks returning {"status":"ok"}.

05:30 PM

Reviewed Docker events available in the supplied time range.

Health-check command events were visible, but no restart-cause event was available in the inspected window.

05:40 PM

Compared evidence against the original incident report.

The available evidence confirms previous restarts but does not establish why they occurred or prove the cause of the customer-reported 502 errors.

### Root cause

Not investigated — what I would check next:

The root cause of the API restarts and reported 502 errors is not confirmed by the available evidence.

The container inspection confirms a RestartCount of 2, but the exit code of 0 and current healthy status do not explain the earlier restarts. The absence of an error in the supplied API logs also does not rule out a failure elsewhere in the request path.

Next checks:

Obtain the complete API container logs covering the exact restart timestamps.

Retrieve Docker events and host-level system logs for the same period.

Review reverse proxy or load balancer logs for the 502 responses.

Check memory, CPU, disk and database connection metrics.

Correlate failed upload requests with request IDs and invoice status transitions.

Review readiness and liveness probe behaviour.

Confirm whether invoices remaining in Validated are queued, stuck or failing during submission.

Relevant evidence reviewed:

Docker Compose container status and health.

Container restart metadata and OOM status.

Recent health-check results.

Available Docker events and API logs.

Evidence:

evidence/logs/docker-containers.txt

evidence/logs/docker-health.json

evidence/logs/docker-restart.txt

evidence/logs/docker-state.json

evidence/logs/api-logs.txt

evidence/screenshots/docker-status.png

evidence/screenshots/api-restarts.png

Confidence and open questions: High confidence that the inspected container had restarted twice and was healthy at the time of inspection. Low confidence in the underlying cause. The historical restart timestamps, proxy logs and host metrics are still needed.

### Customer resolution reply OR escalation note

Which one and why: Engineering escalation. The issue potentially affects production availability and requires platform-level investigation. A customer update should be sent while the escalation is active.

Escalation note:

Title: P1 – API restarts and intermittent 502 errors affecting invoice uploads

Impact: Customers report intermittent 502 errors during uploads. Some invoices remain in Validated status. Harbour View has an upcoming go-live, increasing the business impact.

Evidence: Docker inspection reports RestartCount 2. The API container was healthy at inspection time, and recent health checks returned {"status":"ok"}. The supplied API logs do not identify the restart cause.

Investigation completed: Checked Docker Compose status, container restart metadata, OOM status, health checks, available Docker events and API logs.

Current assessment: The restart history is confirmed, but the cause of the restarts and 502 responses is unknown. The current healthy state does not prove that the historical issue is resolved.

Requested action: Platform/on-call engineering to correlate container events, host metrics, reverse proxy logs and application logs around the restart timestamps. Please also investigate requests associated with invoices stuck in Validated.

Next update: Within 30 minutes, or earlier if a confirmed cause or mitigation is identified.

Customer update draft:

Hello Meera,

We have confirmed that the API container has restarted previously and that it is currently reporting healthy status. However, the available logs do not yet establish the cause of the restarts or the reported 502 errors.

I have escalated this to the platform/on-call engineering team to correlate the container, application and proxy logs. We are also checking the invoices that remain in Validated status.

We will provide another update within 30 minutes, including any confirmed mitigation.

Regards,
Support Engineering
### Workaround offered
Avoid repeated upload attempts while the API issue is being investigated.

Preserve the affected invoice numbers and upload timestamps.

Check invoice statuses before retrying any upload.

If the API stabilises, process only invoices confirmed as not already submitted.

Do not mark the incident resolved solely because the health check is currently passing.
### Prevention ideas

Add alerting for repeated restarts and abnormal restart patterns.

Retain container, host and reverse proxy logs for sufficient investigation history.

Add monitoring for invoices remaining in Validated beyond an expected threshold.

Improve request correlation using consistent request IDs across API, worker and ASP calls.

Review readiness/liveness probes and graceful shutdown handling.

Add a production incident dashboard showing API health, error rates, restarts and queue backlog.

## Incident 3 — `inbox/03-al-sabah-fuel-br-co-15.md`

### Acknowledgement

Sent at (exercise clock): Monday 7 December 2026, 5:50 PM GST

Reply:

Hello Mariam,

Thank you for sharing the November invoice file and the BR-CO-15 rejection details.

I understand that the invoice quantities, prices and line amounts match your dispatch records and that you need a clear explanation for your VAT audit.

I will inspect the rejected invoice calculations and compare the portal and ASP validation behaviour to identify why the totals are not matching.

I will share the findings and a recommended correction once the calculation issue is confirmed.

Regards,
Support Engineering
### Priority and justification

Priority: P2 – High.

Why: Multiple invoices are rejected due to a VAT total validation error. This prevents successful submission of affected invoices and creates an audit concern. Other invoices in the same file were accepted, so the evidence suggests a subset of invoice calculations is affected rather than a complete platform outage.

SLA deadlines I am working to (proposed targets):

First response: Within 1 hour.

Next update: Within 2 hours.

Resolution target: Within 1 business day, depending on engineering confirmation and correction of the calculation behaviour.

### Investigation log
Time (exercise clock)

What I checked / did

What I found

06:00 PM

Reviewed the original BR-CO-15 incident and sample file.

Customer reports that several invoices are rejected even though the supplied line details match dispatch records.

06:30 PM

Checked the replay import record.

Replay import 9c888884-1dc6-48e0-990a-85c36e1d665a was completed with 6 invoices: 3 accepted and 3 rejected.

06:40 PM

Queried the rejected invoice records.

Three replay invoices were rejected with BR-CO-15.

06:50 PM

Compared reported and expected totals.

Invoice ASF-2611-0042-H3AB: received 15022.42, expected 15022.43. Invoice ASF-2611-0044-H3AB: received 11817.57, expected 11817.59. Invoice ASF-2611-0046-H3AB: received 5610.99, expected 5611.00.

07:00 PM

Inspected the portal VAT calculation implementation.

The code calculates VAT per line and separately rounds net, VAT and gross totals.

07:10 PM

Inspected the ASP mock BR-CO-15 validation.

The validator compares the rounded inclusive amount against the sum of rounded exclusive amount and VAT amount.

07:20 PM

Compared the code behaviour with the rejected records.

The observed differences are between one and two cents, consistent with a rounding mismatch.
### Root cause

What happened: The replayed Al Sabah invoices were rejected by the ASP mock's BR-CO-15 validation because the rounded tax-inclusive amount did not equal the sum of the rounded tax-exclusive amount and rounded VAT amount. The observed differences were between AED 0.01 and AED 0.02.

Where (component, file:line):

services/api/internal/pint/pint.go:147 — VAT per invoice line is rounded to two decimal places.

services/api/internal/pint/pint.go:171 — gross value is calculated using quantity, unit price and VAT rate.

services/api/internal/pint/pint.go:181–184 — net, VAT and gross totals are rounded separately.

services/asp-mock/main.go:188 — ASP mock rounds values to cents.

services/asp-mock/main.go:227–231 — BR-CO-15 comparison is performed.

Why it happens: The calculation and validation paths round monetary values to two decimal places. Rounding line-level VAT and aggregate totals separately can produce a small difference between the inclusive amount and the sum of the exclusive amount plus VAT. The observed rejected records are consistent with this type of rounding discrepancy.

Evidence:

evidence/logs/al-sabah-vat-code.txt

evidence/logs/al-sabah-asp-validation.txt

evidence/sql/rejected-invoices.txt

Confidence and open questions: High confidence that the replayed rejected invoices fail BR-CO-15 with one- or two-cent differences, and that the code contains separate rounding operations. The exact arithmetic path for each original production invoice should still be confirmed using its original payload and production records. The replay records should not be treated as the customer's original production invoice IDs.

### Customer resolution reply OR escalation note

-Which one and why: Customer resolution update with an engineering follow-up. The replay evidence identifies a likely rounding issue, but a production fix should be confirmed before claiming permanent resolution.

Hello Mariam,

We investigated the BR-CO-15 errors using the supplied file and the available replay records.

The three rejected replay invoices show small differences between the tax-inclusive total and the expected sum of the tax-exclusive total and VAT:

Invoice ASF-2611-0042: AED 0.01 difference.

Invoice ASF-2611-0044: AED 0.02 difference.

Invoice ASF-2611-0046: AED 0.01 difference.

Our code review indicates that the calculation and validation paths round monetary values separately. This can result in small rounding differences, even when the underlying line details are correct.

We are treating this as a calculation issue for engineering review. Please do not manually change invoice values without checking them against your accounting records. We recommend retaining the original dispatch figures and validating any corrected totals with your finance team before resubmission.

Regards,
Support Engineering

### Workaround offered
Review the rejected invoices against the original accounting and dispatch records.

Verify the tax-exclusive, VAT and tax-inclusive totals using the required two-decimal currency precision.

Do not change source quantities or unit prices just to force the validation to pass.

Have the finance team approve any corrected invoice totals before resubmission.

Confirm the original production invoice status before retrying.
### Prevention ideas

Use a consistent monetary calculation strategy across invoice generation and ASP validation.

Use decimal or integer minor-unit arithmetic instead of binary floating-point calculations for currency.

Define whether VAT rounding occurs per line or at invoice level and apply the same rule consistently.

Add automated tests for one-cent and two-cent rounding edge cases.

Add regression tests for multiple VAT rates, quantities and decimal unit prices.

Provide a clear validation error showing the actual and expected totals.

## Incident 4 — `inbox/04-skyline-zahra-not-received.md`

### Acknowledgement
Sent at (exercise clock): Monday 7 December 2026, 7:30 PM

Reply:

Hello Kevin,

Thank you for reporting the missing ASP references for the Zahra Medical invoices.

I understand the concern about invoices showing Submitted in the portal without confirmation from the receiving hospital, particularly with your upcoming payment run.

I will check the invoice statuses, available ASP references and submission logs to determine whether the invoices were accepted or whether the submission process needs further investigation.

Please avoid resending the affected invoices until we have reconciled their delivery status.

Regards,
Support Engineering

### Priority and justification

Priority: P2 – High.

Why: The customer reports that many invoices are marked Submitted but have not been received by the hospital. The absence of ASP references creates uncertainty about delivery and increases the risk of duplicate submissions. The payment run is time-sensitive, but there is no evidence that the entire platform is unavailable.

SLA deadlines I am working to (proposed targets):

First response: Within 1 hour.

Next update: Within 2 hours.

Resolution target: Within 1 business day, subject to ASP reconciliation and safe retry handling.

### Investigation log

Time (exercise clock)

What I checked / did

What I found

07:40 PM

Reviewed the incident report and customer symptoms.

Customer reports 40 invoices submitted through the connector, with only a few appearing to reach the receiving hospital.

08:00 PM

Checked the replay import record.

Replay import f6d544a7-f953-49ef-9bd4-45a3fce343d8 contained 40 invoices and completed processing.

08:10 PM

Queried the 40 replay invoice records.

Eight invoices were Accepted and 32 remained Submitted.

08:20 PM

Checked ASP references and error fields.

The 32 Submitted records had no ASP reference and no recorded error details.

08:30 PM

Reviewed ASP mock rate-limiter configuration.

The configured sender burst was 8 requests, with a refill rate of 2 requests per second.

08:40 PM

Reviewed ASP submission handler behaviour.

The ASP mock returns HTTP 429 when the sender rate limit is exceeded.

08:50 PM

Reviewed the application submission response handling.

The handler processes HTTP 200 and 422, and selected 5xx responses, but has no explicit HTTP 429 handling branch.

09:00 PM

Compared the code findings with the replay records and logs.

Repeated HTTP 429 responses were present in the API logs. This is consistent with invoices remaining Submitted without an ASP reference.

### Root cause

What happened: In the replay, eight invoices were Accepted and 32 remained Submitted without ASP references. The ASP mock has a sender rate limit and returns HTTP 429 when the limit is exceeded. The application submission handler does not have a specific HTTP 429 handling branch.

Where (component, file:line):

services/asp-mock/main.go:35–40 — sender rate-limit configuration: burst of 8 and refill rate of 2 requests per second.

services/asp-mock/main.go:268–284 — rate-limit check and HTTP 429 response.

services/asp-mock/main.go:291–317 — ASP response behaviour for normal validation and acceptance.

services/api/internal/submit/submit.go:105–117 — invoice status changes to Submitted before the ASP request.

services/api/internal/submit/submit.go:119–131 — ASP request and response logging.

services/api/internal/submit/submit.go:133–155 — explicit handling for HTTP 200, 422 and selected 5xx responses.

Why it happens: The application changes the invoice status to Submitted before making the ASP request. When the ASP responds with HTTP 429, the current response handling does not explicitly classify that response as a retryable failure. As a result, the invoice can remain Submitted without an ASP message reference or recorded failure status. This makes the portal status misleading and prevents a normal retry path from handling the rate-limited request correctly.

Evidence:

evidence/sql/zahra-invoices.txt

evidence/logs/asp-rate-limit-code.txt

evidence/logs/api-logs.txt

evidence/logs/submission-lifecycle-code.txt

Confidence and open questions: High confidence that the replay records show 8 Accepted and 32 Submitted, and that the code lacks explicit HTTP 429 handling. The replay logs show repeated 429 responses. This strongly supports the explanation for the replay behaviour. The original customer's production requests still need to be reconciled against the ASP records before concluding that the same exa

### Customer resolution reply OR escalation note

Which one and why: Engineering escalation with a customer update. A code change is needed to handle rate limiting safely, and the existing invoices must be reconciled before retrying.

Engineering escalation note:

Title: Zahra Medical – HTTP 429 rate limiting leaves invoices in Submitted status

Impact: In the replay, 40 invoices were processed. Eight were Accepted and 32 remained Submitted without ASP references.

Evidence: The ASP mock has a sender burst limit of 8 and refill rate of 2 requests per second. The mock returns HTTP 429 when the limit is exceeded. The API submission handler does not explicitly handle HTTP 429.

Likely cause: The invoice is marked Submitted before the ASP request. When HTTP 429 is returned, the response is not handled as a retryable failure, leaving the invoice without a confirmed ASP reference.

Requested action: Implement explicit HTTP 429 handling, honour the Retry-After header, add exponential backoff with jitter, and ensure retries are idempotent. Reconcile existing Submitted invoices against ASP records before retrying them.

Risk: Blindly resending invoices could create duplicate submissions if the ASP accepted a request but the response was not recorded.

Customer update draft:

Hello Kevin,

We investigated the available replay records and found that eight invoices were Accepted, while 32 remained Submitted without ASP references.

Our investigation identified a possible rate-limiting issue. The ASP can return HTTP 429 when requests exceed its configured limit, and the current submission handler does not explicitly handle this response.

We are escalating the handling of rate-limited requests to engineering. Before recommending any resend, we need to reconcile the affected invoice numbers with the ASP to avoid duplicate submissions.

Please continue holding the affected invoices for now. We will provide an invoice-level status update after reconciliation.

Regards,
Support Engineering

### Workaround offered

Do not blindly resend invoices that are already marked Submitted.

Reconcile the invoice numbers and ASP references before attempting another submission.

If the ASP confirms that an invoice was not received, retry it through a controlled process after confirming that it is safe.

If supported, submit in smaller batches with controlled spacing between requests until permanent rate-limit handling is implemented.

### Prevention ideas

Handle HTTP 429 explicitly as a retryable response.

Respect the Retry-After header.

Implement exponential backoff with jitter.

Make submission retries idempotent.

Avoid marking an invoice as successfully submitted before receiving a confirmed ASP response.

Introduce a separate status such as Submission Pending or Retry Scheduled.

Add alerts for invoices that remain Submitted without an ASP reference beyond an expected time.

Record the ASP response status and message ID for every submission attempt.

## Incident 5 — `inbox/05-sidr-cafe-date-error.md`

### Acknowledgement

Sent at (exercise clock): Monday 7 December 2026, 09:15 PM GST

Reply:

Hello Aisha,

Thank you for sharing the Sidr Cafe invoice file and the date validation error.

I understand that the dates are valid in your Excel sheet and that all invoices in the file are being rejected.

I will check the date format expected by the import process and compare it with the date values in the supplied file. I will share the correct format and a safe way to prepare the file for upload.

Regards,
Support Engineering
> …

### Priority and justification

Priority: P3 – Normal.

Why: The entire supplied file is rejected because the date format does not match the importer's accepted format. This blocks the customer's invoice workflow, but the issue appears isolated to a specific file format and a clear workaround is available.

SLA deadlines I am working to (proposed targets):

First response: Within 4 business hours.

Next update: Within 1 business day.

Resolution target: Provide the correct date-format workaround within 1 business day and raise a product 

### Investigation log

Time (exercise clock)

What I checked / did

What I found

09:20 PM

Reviewed the customer report and sample file.

All four replay invoices were rejected with a date-format validation error.

09:40 PM

Queried the rejected invoice records.

The replay import 9990bd7e-628a-44da-8f86-ec48af889677 contained four invoices, all rejected.

09:50 PM

Checked the invoice validation code.

Issue date and due date are passed to the date parser. Invalid dates produce AE-BR-04.

10:00 PM

Reviewed the date parser implementation.

The parser accepts ISO YYYY-MM-DD strings and Excel serial numbers.

10:10 PM

Compared the accepted formats with the sample data.

The supplied file contains dates in DD/MM/YYYY format, such as 13/11/2026 and 13/12/2026.

10:20 PM

Confirmed the format mismatch.

The date values are not accepted by the current parser because DD/MM/YYYY is not among its supported string formats.

### Root cause

What happened: All four invoices in the replay were rejected because their issue-date or due-date values used the DD/MM/YYYY format, while the importer expects ISO YYYY-MM-DD strings or Excel serial date values.

Where (component, file:line):

validate/validate.go:113–117 — issue date and due date validation using sheet.ParseDate.

sheet/sheet.go:167–185 — date parser implementation and accepted formats.

Why it happens: The importer supports ISO-formatted date strings and Excel serial numbers. It does not currently accept dates written as DD/MM/YYYY. Therefore, a date that is valid in the customer's local Excel format can still fail the application's input validation.

Evidence:

evidence/logs/sidr-date-validation-code.txt

evidence/logs/sidr-date-parser-code.txt

evidence/sql/rejected-invoices.txt

Confidence and open questions: High confidence in the format mismatch based on the supplied replay data and source code. The customer should confirm whether their spreadsheet exports dates as text or Excel serial values before any further upload.

### Customer resolution reply OR escalation note

Which one and why: Customer resolution reply. The supported input formats and the customer's supplied date format have been identified, so a practical workaround can be provided.

Hello Aisha,

We investigated the date validation errors in the supplied file.

The importer currently accepts date strings in YYYY-MM-DD format and Excel serial date values. Your supplied file uses DD/MM/YYYY, for example 13/11/2026, which is not currently accepted by the import process.

Please update the issue-date and due-date columns to use the ISO format YYYY-MM-DD. For example:

13/11/2026 should be entered as 2026-11-13.

13/12/2026 should be entered as 2026-12-13.

Please verify the dates after formatting and retain a copy of the original file. Once the file has been corrected, you can prepare it for a controlled upload.

We will also record this as a product improvement opportunity so that the system can provide clearer guidance or support additional regional date formats in the future.

Regards,
Support Engineering

### Workaround offered

Convert the issue-date and due-date columns to YYYY-MM-DD.

Verify that the converted dates represent the correct calendar dates.

Alternatively, use valid Excel serial date values if the import process supports them.

Keep a copy of the original file before making changes.

Test the corrected file through the approved upload process.

### Prevention ideas

Support additional unambiguous date formats where appropriate.

Detect common regional date formats and show a helpful validation message.

Include accepted date formats in the upload template and documentation.

Provide an example file with correctly formatted issue and due dates.

Add automated tests for ISO dates, Excel serial dates and unsupported regional date formats.



## Overall

### Prioritisation

My working order was based on customer impact, business urgency, potential data integrity risk and the amount of evidence available.

API restart – P1 provisional: I treated this as the most urgent because repeated restarts, reported 502 errors and invoices stuck in Validated could affect production availability. I involved the platform/on-call team because the cause was not confirmed.

Falcon Builders – P2: Repeated uploads and duplicate warnings create a risk of duplicate invoices and uncertainty about which documents were processed.

Al Sabah Fuel – P2: Multiple VAT validation rejections affect invoice submission and require a reliable explanation for the customer's audit.

Zahra Medical – P2: Missing ASP references create delivery uncertainty and a risk of duplicate submissions. The payment run makes timely reconciliation important.

Sidr Cafe – P3: The issue affects all invoices in the supplied file, but the date-format mismatch is clearly identified and has a practical workaround.

I adjusted my investigation focus as evidence became available. I prioritised the API incident initially because it could represent a production-wide issue. I then focused on Al Sabah, Zahra and Sidr because their replay records and source code allowed more concrete findings. I kept Falcon and the API restart root causes unconfirmed rather than making unsupported conclusions.

### What I would do differently

I would establish the impact and scope of every incident before deciding whether it affects one customer or multiple customers.

I would collect original production import IDs, timestamps and request IDs at the beginning of each investigation.

I would distinguish replay data from original production data more clearly throughout the investigation.

I would create a timeline correlating API requests, worker activity, database status changes and ASP responses.

I would avoid retrying or re-uploading customer invoices until their existing delivery status is confirmed.

I would use a consistent evidence checklist so that every root-cause statement is supported by logs, database results or source code.

I would communicate provisional findings separately from confirmed root causes.

### What I learned / what I would need to learn

During this exercise, I learned more about the relationship between an invoice import, validation, submission to an ASP and final acceptance.

The main concepts I worked with were:

Docker and container health: Checking container status, restart counts, health checks and container state.

Application logs: Reviewing request logs and identifying whether an error is actually supported by the available log evidence.

SQL investigation: Querying invoice and import records to compare statuses, rejection reasons and ASP references.

Invoice validation: Understanding how business-rule validation can reject otherwise valid-looking invoice data.

VAT calculations: Understanding how rounding differences can affect tax-inclusive and tax-exclusive totals.

HTTP response handling: Understanding how HTTP 429 rate limiting differs from successful responses and validation errors.

Date parsing: Understanding the difference between ISO date strings, Excel serial values and regional date formats.

Source-code investigation: Tracing application behaviour through the upload, validation and submission functions.

I used the supplied source code, logs, SQL output and Docker inspection results to understand the system. I would next study production observability, distributed tracing, retry and idempotency patterns, financial decimal arithmetic, ASP integration standards and incident management practices in more depth.
### Time log (real time)

Date

From–to

What I worked on

3 December 2026

3:00 PM–11:21 PM IST

Reviewed assignment instructions, configured the local environment, investigated all five incidents, examined database records, logs and source code, collected evidence, and prepared the submission report.
### AI usage disclosure

I used ChatGPT as an AI assistance tool to help interpret the assignment instructions, understand investigation steps, organise findings, explain technical concepts and prepare draft report and customer-response wording.

I used AI assistance as a guide, not as a replacement for technical verification. I checked the findings against the supplied project files, source-code references, Docker container information, application logs, SQL query results and replay data.

I did not treat AI-generated explanations as proof of a production root cause. Where the supplied evidence was insufficient, I explicitly recorded the incident as not fully investigated and listed the additional checks required.

All customer replies in this report are drafts only and were not sent to real customers.