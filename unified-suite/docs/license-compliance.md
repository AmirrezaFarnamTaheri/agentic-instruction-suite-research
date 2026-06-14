# License Compliance

## License

Portable Coding-Agent Skill Suite is distributed under the GNU Affero General Public License version 3.0.

AGPL v3 is an intentional distribution decision for this suite until an owner records a different decision. Changing to a permissive license requires an explicit owner-approved relicensing record and a review of all third-party provenance.

The workspace-level rationale is recorded in `docs/LICENSE_DECISION.md` at the repository root.

## Redistribution

Redistributed copies must include:

- `LICENSE.md`
- `THIRD_PARTY_NOTICES.md`
- Copyright notices.
- Source files required to modify and rebuild the suite.
- Any changes made to the suite.

## Network Use

AGPL v3 includes source-availability obligations for modified versions used over a network. If you modify this suite and expose it as part of a hosted or network-accessible service, make the corresponding source available to users of that service under AGPL v3 terms.

## Internal Use

Internal use is allowed under the license terms. Keep local modifications traceable in `CHANGELOG.md` or local release notes so operators can reproduce the deployed state.

## Package Evidence

Release packages include `RELEASE_EVIDENCE.json` with SHA256 checksums. Use the sidecar `.zip.sha256` file to verify the distributed archive.

## Compatibility Review

Before adding third-party content, confirm the terms are compatible with AGPL v3. Do not add proprietary text, code, or assets unless the owner has granted compatible redistribution rights.

When upstream material is ported, preserve required attribution in `THIRD_PARTY_NOTICES.md` and confirm the release package includes that file.
