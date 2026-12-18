# Build checklist

Use this when work stores personal data or verifies identity. Paths are relative
to the harness root (see `../SKILL.md`). Each line names its rule source in
`security/security-baseline.md`; read the section for the rule. Platform rules,
such as backups and MFA, stay with the Platform and operations section.

- [ ] Add each new table, column, bucket, log, and vendor that holds personal data to the `DESIGN.md` Personal data section, with purpose and retention, before you build; collect no field the section omits (Personal data).
- [ ] Treat a hash or HMAC of an identifier as personal data (Personal data).
- [ ] Extend the export path and the delete-account path to every new data item, Storage objects and vendor copies included (Personal data).
- [ ] Re-encode uploaded images on the server and store them under random IDs (Personal data).
- [ ] Store phone numbers in E.164, and keep sign-up, sign-in, and reset responses the same whether or not the account exists (Personal data).
- [ ] Keep personal data out of URLs, analytics events, logs, and error reports; identify users to Sentry by internal ID only (Personal data).
- [ ] Keep Sentry `dataCollection` and replay masking as the section sets them (Personal data).
- [ ] Use seed data only in local and preview databases (Personal data).
- [ ] When the product verifies identity, store only the vendor's verification ID, result, date, and vendor name (Identity data).
- [ ] Never store a raw ID number: compute the keyed HMAC with a `key_id` on the server, from a verified webhook or server call, and drop the raw value (Identity data).
- [ ] Call the vendor from one server module with a scoped key, and send a vendor redact request on deletion (Identity data).
- [ ] Ask counsel before launch which privacy and biometric laws apply, and record the answer in the `DESIGN.md` section (Personal data, Identity data).
