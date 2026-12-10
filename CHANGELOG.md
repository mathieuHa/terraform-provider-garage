# Changelog

Every pull request that changes what users get adds a line under `## Unreleased`. A release renames that heading to `## X.Y.Z (YYYY-MM-DD)`; the release notes are that section, followed by a standard footer.

Sections, in this order and only when they have entries: `### Security`, `### Added`, `### Changed`, `### Deprecated`, `### Removed`, `### Fixed`. A version can start with a one-paragraph summary. `scripts/release-notes.sh check` checks this format in CI.

## Unreleased

## 0.1.2 (2026-12-10)

Upgrading is recommended: 0.1.0 and 0.1.1 were built with Go 1.25.8, which no longer gets security fixes.

### Security

- Built with Go 1.27.5. The earlier binaries carry about 30 advisories of the Go 1.25.8 standard library, several in the TLS client, the certificate verification and the HTTP client the provider uses to reach the admin API.
- `golang.org/x/net` v0.65.0, `golang.org/x/text` v0.45.0 and `google.golang.org/grpc` v1.85.1 fix the advisories reachable from the provider.
- Redirects from the admin API are no longer followed: Go sends the token again on a redirect to the same host, even from `https` to `http`. A redirect is reported as an error, with its target.
- A warning when `endpoint` is a plain `http://` URL to another machine, as the token then crosses the network unencrypted, and when `insecure = true`.
- Responses larger than 64 MiB are refused instead of being read into memory.
- Release builds no longer restore the shared Go build cache and use a pinned GoReleaser. CI pins its tools by version and its container images by digest.

### Changed

- `endpoint` must be an `http://` or `https://` URL.
- `garage_key` only reads the secret from Garage when the state has none, after an import, instead of on every refresh.

### Fixed

- `data.garage_admin_token` looked up by `name` could return another token, as Garage's search also matches the beginning of a token ID. It now fails when no token has that name.

## 0.1.1 (2026-11-23)

### Added

- A documentation site, <https://mathieuha.github.io/terraform-provider-garage/>: quickstart, guides (concepts, application credentials in OpenBao or Vault, static website, lifecycle and CORS rules, scoped admin token, cluster layout, imports), a catalogue of resources and an API coverage page.
- Registry documentation with one page per resource and data source, grouped in subcategories.
- CI applies, replans and destroys every guide example, and checks with an S3 client that permissions, local aliases, `allow_create_bucket`, quotas, website hosting and CORS rules take effect.

### Changed

- The `garage_key` documentation no longer suggests importing credentials from another S3 service: Garage only accepts keys in its own format.
- The `max_age_seconds` description of CORS rules says that Garage 2.5 stores it but does not send it in preflight responses.
- GitHub Actions updated to their latest releases, on the Node 24 runtime.

## 0.1.0 (2026-11-20)

First release, for the Garage admin API v2, tested with Garage 2.3.0 and 2.5.0 and with OpenTofu and Terraform.

### Added

- Resources: `garage_bucket` (quotas, website with routing rules, CORS and lifecycle rules), `garage_bucket_alias`, `garage_bucket_permission`, `garage_key`, `garage_admin_token` and `garage_cluster_layout`.
- Data sources: `garage_bucket`, `garage_buckets`, `garage_key`, `garage_keys`, `garage_admin_token`, `garage_cluster_health`, `garage_cluster_status`, `garage_cluster_layout` and `garage_node`.
- Releases signed with the key in `signing-key.asc`.
