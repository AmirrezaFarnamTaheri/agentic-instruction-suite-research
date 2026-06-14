# Validation Notes: MCP Description Compressor

## Required Checks

1. Parse the input payload before compression.
2. Parse the output payload after compression.
3. Confirm only selected fields changed.
4. Confirm protected terms remain present.
5. Run a client or gateway smoke test if the compressed payload will be used live.

## Unsafe Fields

Never compress names, IDs, schemas, enum values, auth scopes, default values, or executable examples. If a server uses `description` to carry legal or security policy, exclude that specific field.

