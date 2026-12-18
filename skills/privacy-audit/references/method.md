# Data method

Run in steps 2 and 3, before scoring the check files. Paths are relative to the harness root (see `../SKILL.md`). Inputs: the step 1 context, migrations, storage buckets, server code, vendor SDK config, and the `DESIGN.md` Personal data section. These steps only read. Nothing runs or sends a request.

## 1. Inventory the data items

List every place that holds personal data, such as contact details, addresses,
images, IP addresses, and identity verification results. A hash or HMAC of any of
them counts too. Find them three ways and reconcile the lists:

- **Schema:** tables and columns in migrations, and storage buckets.
- **Code:** logs, error reports, analytics events, and vendor calls.
- **`DESIGN.md`:** the Personal data section.

One row per data item: fields, purpose, retention, and file path. An item found in
code or schema and missing from the `DESIGN.md` section fails PRIV-07. An item
listed in the section and not found is a lead.

## 2. Flow walk

Per data item, trace where the data goes. Name the routes that read it and the
responses that return it. Name the URLs, logs, error reports, analytics events, and
replay sessions that can carry it, and the vendors that receive it. Trace each
answer to file:line. A vendor that receives personal data and is missing from the
section fails PRIV-07.

## 3. Export and deletion walk

Act in the code as a user who asks for their data, then deletes their account.
Follow the export path and the delete path from the UI to every data item in the
inventory. Deletion must reach rows, Storage objects, vendor copies, the deletion
log, and, when the product verifies identity, the vendor redact request. Record
each item in the report's reach table: data item, export reaches it, deletion
reaches it, evidence.
Missing code is a fail, not "unverified".
