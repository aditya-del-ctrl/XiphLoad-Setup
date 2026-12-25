# Setup signing checklist

The request is pending. Keep the repository variable SIGNPATH_ENABLED set to false until the Foundation authorizes this repository, the installer and its embedded Inno uninstaller. Confirm the approved scope before importing policies. Do not use a desktop-only approval for packaging.

## One-time activation

1. Follow the [desktop checklist](https://github.com/aditya-del-ctrl/XiphLoad/blob/main/signpath/README.md). Configure the SignPath GitHub connector for this repository as well. Limit the setup policy to trusted main builds of setup.yml and its local reusable sign.yml workflow. Require a human approver in SignPath for each request. All team members must use MFA.
2. Import [uninstaller.xml](uninstaller.xml) and [installer.xml](installer.xml) as separate artifact configurations. Validate each in SignPath against a ZIP containing only the indicated file. Use a submitter scoped to the approved setup policy. Both receive a required version parameter such as 1.6.0.0. Inno 6.7.1 uses a fixed internal helper file version of 51.1054.0.0. Both product versions track the desktop. Check the service interpretation of padded Inno string fields with the actual sample before release.
3. In GitHub Settings → Environments → **signpath-release**, keep owner approval and the main branch restriction. Set the environment **secret** SIGNPATH_API_TOKEN. Set environment **variables** SIGNPATH_ORGANIZATION_ID, SIGNPATH_PROJECT_SLUG, SIGNPATH_SIGNING_POLICY_SLUG, SIGNPATH_UNINSTALLER_CONFIG and SIGNPATH_INSTALLER_CONFIG. The last two values must be distinct artifact configuration slugs.
4. In Settings → Secrets and variables → Actions → Variables, set **repository variable** SIGNPATH_PUBLISHER_SUBJECT to the independently confirmed full Authenticode subject. This public identity is checked before the installer build and after each signature. Do not put any secret into a variable. Enable the **repository variable** SIGNPATH_ENABLED only when ready.
5. Optional automatic dispatch uses SETUP_DISPATCH_TOKEN from the protected desktop environment only. No cross-repository read token is needed for the public desktop artifacts. Without dispatch credentials, run Setup manually from main and enter the successful signed Windows workflow run ID as desktop_run. Blank means unsigned preview.

## Verification

The workflow checks the source workflow, repository, branch, conclusion and signed desktop checksum, publisher, timestamp and metadata. It signs the helper first, then Inno embeds it and the signed desktop. A Windows runner verifies installed files, upgrade and removal before the setup signing request. Approve both requests only after reviewing their provenance. The final XiphLoad-installer-signed artifact contains the versioned setup and SHA256SUMS.txt.

Regular preview builds use the pinned unsigned desktop asset. Pull requests also test the Inno embedding path using a disposable untrusted test certificate. The test key is non-exportable, stays on the disposable runner and is never uploaded or added to trusted roots. No preview or PR submits a SignPath request.

Before publishing, test the signed installer, installed program, media helpers and uninstaller with Smart App Control enabled. Include a Code signing policy link in release notes. No release is published automatically. Set SIGNPATH_ENABLED to false to stop new requests and cancel any pending deployments separately.
