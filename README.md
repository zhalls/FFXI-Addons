# FFXI Addons

![Game](https://img.shields.io/badge/Game-Final%20Fantasy%20XI-blue)
![Language](https://img.shields.io/badge/Language-Lua-000080)
![API](https://img.shields.io/badge/API-VanaCore-purple)
![Environment](https://img.shields.io/badge/Environment-CatsEyeXI-green)

A collection of addons for Final Fantasy XI, developed, modernized, and maintained by **Lunez (zhalls)**.

This repository focuses on improving the FFXI gameplay experience through intuitive interfaces, efficient implementations, reliable functionality, and native API integration.

## Addon Collection

### SMNBar - **A modernized, state-aware Summoner hotbar.**
### VeryFancyTrusts - **Native VanaCore Trust management.**

[SMNBar documentation](smnbar/README.md) | [VeryFancyTrusts documentation](veryfancytrusts/README.md) | [Downloads](https://github.com/zhalls/FFXI-Addons/releases) | [Report an issue](https://github.com/zhalls/FFXI-Addons/issues)

## Compatibility

Refer to each addon's documentation for specific requirements, dependencies, compatibility limitations, and installation instructions.

## Downloads and Installation

Versioned addon packages are available through the [Releases](https://github.com/zhalls/FFXI-Addons/releases) page.

Each addon includes its own documentation covering installation, configuration, commands, and supported functionality.

The main branch contains the repository's source code and documentation.

### Maintainer: draft releases

To prepare a release, update the addon's version and changelog, commit the intended source, then create and push a tag using four numeric version components:

- `smnbar-vX.Y.Z.W` creates `SMNBar_vX.Y.Z.W.zip` and a draft named `SMNBar vX.Y.Z.W`.
- `veryfancytrusts-vX.Y.Z.W` creates `VeryFancyTrusts_X.Y.Z.W.zip` and a draft named `VeryFancyTrusts vX.Y.Z.W`.

The `Addon draft releases` workflow packages the complete tagged addon directory, retaining that directory as the ZIP's top-level folder, and opens a **draft** release with installation and documentation links. Review the draft and download/test its ZIP before publishing it manually. The workflow does not publish releases; malformed versions or duplicate release tags fail rather than being published or overwritten.

## Development Philosophy

Development across this repository emphasizes:

- **Performance** — Efficient resource usage and reduced unnecessary processing.
- **Reliability** — Predictable behavior, state validation, and defensive programming.
- **Native integration** — Prefer native APIs over unnecessary external dependencies.
- **Usability** — Intuitive interfaces and practical gameplay improvements.
- **Maintainability** — Clear documentation, modular code, and consistent versioning.
- **Validation** — In-game testing and API-driven diagnostics.


## Support and Feedback

Use the repository's [Issues](https://github.com/zhalls/FFXI-Addons/issues) page to report bugs, request features, or provide feedback.

When reporting an issue, include the addon name, version, client environment, and steps to reproduce the problem.

## Licensing

Licensing is maintained individually for each addon. Refer to the applicable LICENSE and attribution notices within each addon's directory.

Third-party assets and dependencies remain subject to their respective licensing terms.

## Maintainer

**Lunez** — [zhalls](https://github.com/zhalls)

---

*FINAL FANTASY XI is a registered trademark of Square Enix. This repository is an independent community project and is not affiliated with Square Enix.*
