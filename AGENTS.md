# Home Assistant Apps contributor guide

Run `git status -sb` first and preserve unrelated changes. Work in this repository only. Bring MCP is a pinned npm dependency maintained in its own project. This repository is public. Never commit credentials or runtime profiles.

## Layout

- Keep repository metadata in repository.yaml and one directory per app.
- Update bring-mcp/config.yaml and both translations together. Keep the slug stable across upgrades.
- Keep both READMEs and DOCS.md free of pinned app versions and temporary test reports. Link to the changelog and releases. Keep architecture badges aligned with config.yaml.
- Keep the official Home Assistant Alpine base, its /init entrypoint and init: false together. Use Node.js 24 LTS. Review major upgrades separately. Commit package-lock.json with dependency changes.
- Review tunnel releases with scripts/tunnel-update.sh. Verify both Linux checksums and release notes before applying updates.

## Beta channel

On beta, use a fresh X.Y.Z-beta.N version and matching changelog entry. A push changing bring-mcp/config.yaml triggers beta.yml. Verify both native builds and anonymous manifest access before announcing the beta. Keep the beta app name, defaults and publishing workflow off main.

## Releases

Before every Home Assistant update, prepend a ## X.Y.Z section with user-facing bullets and any migration steps to bring-mcp/CHANGELOG.md. Use the same notes for GitHub. Dispatch Release Bring MCP from main with a higher app version. Normal CI has read-only repository contents access. Release builds push candidates to GHCR. On first publication, make the package public and rerun failed jobs if the anonymous manifest check fails. Verify the store commit, tag and GitHub release before reporting success. Never reuse an already published version.

## Checks

From the repository root, run the following before committing. Use npm ci for a fresh checkout or lockfile change.

```sh
ruby bring-mcp/tests/translations.rb
(cd bring-mcp && npm ci --ignore-scripts && npm run test && npm run build)
git diff --check
```

Review staged changes with `git diff --cached --check`. After pushing, verify the Home Assistant linter and both native Linux builds in GitHub Actions. The npm build only checks the entrypoint and binary.

## Boundaries

Use synthetic credentials for tests. Keep real options, keys, profiles and list contents out of Git, logs and images. Ask before connecting a live tunnel, changing a shopping list, deploying or publishing. Keep workflow permissions minimal and pin actions by commit SHA.

## Container security

CI can upload security events. Only release builds may push images. Keep both Linux SHA256 hashes in .github/actions/trivy/action.yml aligned with the pinned Trivy release. Test gate.sh with fixed and unfixed critical findings before changing enforcement. Review both published image scans after a release.
