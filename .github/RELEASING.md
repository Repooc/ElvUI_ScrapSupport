# Build and announcement setup

README.md is the public addon description imported by addon platforms. Keep build status, compatibility investigation, and release maintenance notes out of it.

## Workflows

- Branch pushes run script checks, generate development notes, package development builds for CurseForge/Wago, save ZIPs and notes as workflow artifacts, and notify the development Discord webhook when configured.
- Version-tag pushes (for example `2.3` or `v2.3`) generate release notes, publish packages to CurseForge/Wago/GitHub, save artifacts, refresh the community website when configured, and send/crosspost the release announcement when configured.
- After successful packaging, a separate job updates `X-PreviousVersion` on `main` for the latest reachable stable tag. Prerelease or stale tags do not change the source fallback. Packaged versions continue to use `@project-version@` substitution.

Full checkout history is required. Generated notes and packages live in `.release/`, which is ignored by Git and excluded from addon packages. Root `CHANGELOG.md` is retained as historical content; it is not the build changelog.

Notes include `feat`, `fix`, and `perf` commit subjects, grouped as Added, Fixed, and Improved. Other commit types and the `internal` scope are omitted. Write included subjects for players; infrastructure-only releases use a maintenance note.

## Client metadata

ElvUI 16.04 is the minimum supported baseline. Its tagged source was checked for the bag-frame list, slot-update signature, and slot-count helper used by this plugin. Earlier versions have not been qualified.

Current interface targets are the intersection of ElvUI's and Scrap 12.1.13's declarations: `11509, 16001, 20506, 50504, 120107`. Titan `38002` and Retail PTR `120200` remain unverified with Scrap. Ordinary Wrath `30404` metadata does not establish Titan support. In-game verification of the updated plugin remains pending; revisit these targets before publishing a release.

## Repository secrets and variables

Existing repository secret names were verified on 2026-12-10; values were not read or changed.

- `CF_API_TOKEN`, or the existing `CF_API_KEY` fallback: passed to the packager as `CF_API_TOKEN`.
- `WAGO_API_TOKEN`: Wago package upload.
- `GITHUB_TOKEN`: supplied automatically by Actions; release workflow requests `contents: write` for GitHub releases and source-version commits.
- `DISCORD_COMMITS_WEBHOOK`: optional development commit notifications.
- `ANNOUNCER_BOT_TOKEN`: optional release announcement and crosspost.
- `DEPLOY_REPOOC_ORG`: optional community website refresh; its failure does not block the announcement.
- Repository variable `DISCORD_RELEASE_FORMAT`: `embed` or `v2`. Currently set to `v2`; workflow defaults to `embed` when absent.

Release news channel remains `1164433316976537620`. Addon UI and README support links use the canonical invite URL `https://repoocreforged.dev/discord`. Discord announcements include both an Addon Support link directly to channel `1168228923411284048` in server `1162274244487561216` and a separate Join Discord invite for readers outside the server. An existing secret named `DISCORD_NEWS_CHANNEL_ID` is not consumed; the workflow retains the established channel ID explicitly.

Actions are enabled. Repository default token permissions are read-only; the release workflow explicitly requests the write permission it needs. Branch protection may still require adapting the source-version push job if direct bot pushes are blocked.

## Announcement checks and recovery

The announcement includes release notes, addon download links, support links, and the shared banner. It disables automatic mentions. Both embed and Components V2 payloads have offline tests.

Run all CI-script checks locally without sending messages:

```text
python .github/scripts/test_changelog.py
python .github/scripts/test_announce_release.py
python .github/scripts/test_update_source_version.py
```

Generate notes with `python .github/scripts/changelog.py --output .release/CHANGELOG.md` after creating `.release/`. To inspect an announcement, set `GITHUB_REF_NAME` and `GITHUB_REPOSITORY=Repooc/ElvUI_ScrapSupport`, then run `python .github/scripts/announce_release.py --changelog .release/CHANGELOG.md --format v2 --dry-run`. Dry-run requires no bot token and performs no network requests.

If a message posts but crossposting fails, the script reports its ID. Publish that message manually or rerun the script with `--message-id ID`; do not resend a new announcement. Re-running the whole release workflow can post another message.

No workflows, uploads, website refreshes, or live Discord messages were triggered while preparing this setup. A future branch/tag push activates the corresponding workflow.

## Development commit messages

Branch builds use the addon-owned `.github/scripts/announce_commits.py` sender
with the existing `DISCORD_COMMITS_WEBHOOK` secret. These are ordinary webhook
messages: they are never published or crossposted and need no announcement bot.
Release publishing remains controlled by the separate release workflow.

`DISCORD_COMMITS_FORMAT` is a repository variable: `v2` (default) or `embed`.
Components V2 uses a branded container with addon/branch information, linked
commit titles, authors, short body excerpts, compare/build links, and a community
banner on the final part. Both formats use the same commit groups. All pushed
commit entries are included, including internal commits; long text is shortened
with links to full commits. The sender splits at five commits or the text budget,
whichever comes first, so large pushes do not exceed Discord's message limits.

HTTP failures fail the notification step. Rate-limit responses receive bounded
retries using Discord's retry delay; uncertain sends are not automatically retried.
Successful message IDs appear in logs and the Actions step summary. After a
partial failure, inspect Discord and resume using the original push event and
`--start-part N` from the error. Rerunning the whole job can duplicate earlier parts.
No automatic format fallback resends an uncertain message.

Run `python .github/scripts/test_announce_commits.py` for offline payload and
mocked-delivery tests. To preview payload JSON without secrets or network calls:

```sh
python .github/scripts/announce_commits.py --event push-event.json --addon-name "Scrap Support" --dry-run
```

Add `--format embed` to inspect the alternate layout. Tests and dry runs never
send messages. Live webhook rendering still requires an actual branch build.
