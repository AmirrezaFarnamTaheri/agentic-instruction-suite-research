# Evidence Map: MCP Description Compressor

## Donor Evidence

| Donor artifact | Useful pattern | Port decision |
|---|---|---|
| `vendor/caveman/src/mcp-servers/caveman-shrink/compress.js` | Pure local compression of description fields with protected code, URL, path, identifier, and version segments. | Ported as `compress_mcp_descriptions.js` with ASCII sentinels compatible with suite text hygiene. |
| `vendor/caveman/tests/test_mcp_shrink.js` | Regression checks for articles, filler, hedges, code blocks, inline code, URLs, paths, identifiers, and nested JSON fields. | Converted into required validation expectations and local script behavior. |
| `vendor/caveman/src/mcp-servers/caveman-shrink/spawn-options.js` | Windows needs shell handling for `.cmd` shims while POSIX should avoid shell quoting surprises. | Captured as operational guidance rather than copied into the compressor script. |

## Suite Integration

- Category: local infrastructure and tool discovery.
- Required preflight: `mcp-resource-navigator`.
- Conditional safety gate: `prompt-injection-auditor`.
- Conditional consult: `token-budgeter`.

