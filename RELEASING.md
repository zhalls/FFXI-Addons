# Releasing an addon

This guide is for maintainers preparing a downloadable addon release. Releases are created as drafts; they become public only after manual review and publication.

## Prepare the version

1. Update the addon's `addon.version` value and changelog.
2. Run the addon's documented tests and verify the installation instructions.
3. Commit the intended release files. The tag must point to the exact source you want packaged.

## Create and push a tag

Use four numeric version components, and make the tag version match `addon.version` exactly:

| Addon | Tag pattern | ZIP asset | Draft title |
|---|---|---|---|
| SMNBar | `smnbar-vX.Y.Z.W` | `SMNBar_vX.Y.Z.W.zip` | `SMNBar vX.Y.Z.W` |
| VeryFancyTrusts | `veryfancytrusts-vX.Y.Z.W` | `VeryFancyTrusts_vX.Y.Z.W.zip` | `VeryFancyTrusts vX.Y.Z.W` |

Replace `X.Y.Z.W` with the addon's version, then create and push the tag. For example:

```sh
git tag smnbar-v4.4.2.3
git push origin smnbar-v4.4.2.3
```

Pushing a matching tag starts the **Addon draft releases** workflow. It validates the version, packages the complete tagged addon directory with that folder as the ZIP's top-level directory, and creates a draft release with installation and documentation links.

## Review and publish

Open the draft on GitHub and verify the title, notes, ZIP contents and installation steps. Download and test the ZIP before manually publishing the release. The workflow does not publish releases automatically. Invalid versions, missing package documentation and duplicate release tags cause the workflow to fail.
