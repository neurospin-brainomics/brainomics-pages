# brainomics-pages
Brainomics web pages

Published pages are in the `/docs` folder.

To access the pages use this URL: [https://neurospin-brainomics.github.io/brainomics-pages/](https://neurospin-brainomics.github.io/brainomics-pages/)

## Publication

The site is deployed by the [Publish the site](.github/workflows/publish.yml) workflow (Settings > Pages > Source: *GitHub Actions*). It builds `docs/` with Jekyll, as GitHub Pages did before, and adds the files of a [Deploy](https://github.com/neurospin-brainomics/Deploy) release to `deploy/assets/`.

The workflow runs:
- automatically, after each Deploy release: the `publish` job of the Deploy release workflow starts it with the new tag;
- after a push to `docs/`, `keys/` or `.github/`, with the latest Deploy release;
- by hand (Actions > *Publish the site* > *Run workflow*), with an optional tag. An older release than the one online is refused, unless `force` is set.

Before publishing, `.github/verify-release.sh` checks the release:
- the tag;
- that all the files are there, and no unsigned one;
- `TAG`;
- the checksums;
- the Ed25519 signature of `SHA256SUMS`, with the public key `keys/release-key.der`.

The key is a copy of `src/lib/release-key.der` in Deploy: update both together.

The release files are never committed: `docs/deploy/assets/` is ignored.

### Setup

The workflow reads the private Deploy releases through an organization GitHub App. The App:
- has the repository permissions *Contents: read* and *Actions: write*;
- is installed on Deploy and brainomics-pages only.

Each workflow narrows its token further:
- here, *Contents: read* on Deploy;
- in Deploy, *Actions: write* on this repository.

In both repositories, two settings hold its credentials:
- the variable `PAGES_APP_CLIENT_ID`: the App's Client ID;
- the secret `PAGES_APP_KEY`: its private key.
