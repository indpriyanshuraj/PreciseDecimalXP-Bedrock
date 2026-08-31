# Contributing

Contributions to Precise Decimal XP are welcome. Keep changes focused on the project, validate what you change, and document user-facing changes accurately.

Please read the [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md) before participating. Security vulnerabilities must be reported through the private process in [`SECURITY.md`](SECURITY.md), not through public issues or discussions.

## Before You Start

For substantial feature, compatibility, or release-process changes, open a [GitHub Discussion](https://github.com/indpriyanshuraj/PreciseDecimalXP-Bedrock/discussions) or issue first when practical. This helps avoid unnecessary implementation work and gives maintainers a chance to clarify the intended behavior.

For small fixes and documentation corrections, a focused pull request is generally sufficient.

## Repository Structure

- [`src/`](src/) — the Minecraft Bedrock resource-pack source.
- [`scripts/build-mcpack.sh`](scripts/build-mcpack.sh) — reproducible package builder.
- [`.github/`](.github/) — contribution forms, templates, Dependabot, and GitHub Actions.
- [`CHANGELOG.md`](CHANGELOG.md) — release history and release declarations.
- [`README.md`](README.md) — user-facing documentation.
- [`SECURITY.md`](SECURITY.md) — private vulnerability reporting.
- [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md) — community standards and reporting.

## Source Changes

The working pack is under [`src/`](src/). Do not commit generated `.mcpack` files to the repository.

When changing the pack:

- Preserve the existing source structure unless the change requires a structural change.
- Keep Minecraft compatibility claims accurate.
- Consider interactions with other resource packs, especially HUD-related packs.
- Do not introduce unrelated refactoring into a focused change.
- Include the required attribution and license information for any third-party material you add.

## Validation

Run the local build:

```bash
./scripts/build-mcpack.sh
```

The build should produce a valid `.mcpack` in `dist/` and must not modify [`src/`](src/).

Also run:

```bash
git diff --check
```

For changes affecting in-game behavior, test the relevant configuration in Minecraft and record the Minecraft version, platform, and affected precision subpack in the pull request.

Only claim compatibility that you actually verified.

## Documentation

Update [`README.md`](README.md) when user-facing behavior, requirements, installation, compatibility, or release information changes.

Update [`CHANGELOG.md`](CHANGELOG.md) for release-relevant changes. Keep the newest release entry at the top and use the following structure:

```markdown
## [1.1.0] - YYYY-MM-DD

**Channel:** Release

### Added
- ...
```

The channel must be `Release`, `Beta`, or `Alpha` and must match the intended build channel. The release workflow reads the newest entry and derives the tag and package name from it.

For a release, also verify that the version in [`src/manifest.json`](src/manifest.json) matches the changelog version.

## Pull Requests

Use the most appropriate template from [`.github/PULL_REQUEST_TEMPLATE/`](.github/PULL_REQUEST_TEMPLATE/) when available.

A good pull request should:

- explain what changed and why;
- link the relevant issue or discussion when one exists;
- describe actual validation performed;
- mention compatibility impact when relevant; and
- update documentation or the changelog when appropriate.

Do not include screenshots unless a reviewer specifically requests them for a particular reason.

## Issues

Use the available [GitHub issue forms](.github/ISSUE_TEMPLATE/) for normal bug, feature, and documentation reports.

For a bug, provide the Minecraft version, platform, selected precision subpack, reproduction steps, expected behavior, actual behavior, and relevant resource-pack conflicts.

Do not publish security-sensitive information. See [`SECURITY.md`](SECURITY.md) for private vulnerability reporting.

## Release Process

GitHub Actions builds the `.mcpack` and publishes releases from the newest [`CHANGELOG.md`](CHANGELOG.md) entry.

The supported channels are:

```text
Release → vX.Y.Z → precise-decimal-xp-bedrock-vX.Y.Z-release.mcpack
Beta    → vX.Y.Z-beta → precise-decimal-xp-bedrock-vX.Y.Z-beta.mcpack
Alpha   → vX.Y.Z-alpha → precise-decimal-xp-bedrock-vX.Y.Z-alpha.mcpack
```

The corresponding GitHub Release is marked as a pre-release for Beta and Alpha builds.

Do not manually commit generated release packages. They are attached to GitHub Releases by the workflow.

## Reporting Problems With the Project

Normal bugs and documentation problems belong in [GitHub Issues](https://github.com/indpriyanshuraj/PreciseDecimalXP-Bedrock/issues). General questions and ideas can use [GitHub Discussions](https://github.com/indpriyanshuraj/PreciseDecimalXP-Bedrock/discussions).

For Code of Conduct incidents, follow [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md) and report privately to a repository collaborator.

For security vulnerabilities, follow [`SECURITY.md`](SECURITY.md) and use [GitHub Private Vulnerability Reporting](https://github.com/indpriyanshuraj/PreciseDecimalXP-Bedrock/security/advisories/).

## Attribution and Licensing

Respect the license of any third-party material added to the project. Record required attribution in [`NOTICE`](NOTICE) or the relevant documentation when applicable.

The project is licensed under the [Apache License 2.0](LICENSE).
