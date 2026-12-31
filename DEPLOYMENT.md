# Deployment

| Push to | Updates | Workflow |
| --- | --- | --- |
| `main` | https://neo-bd.com (live) | `.github/workflows/deploy-live.yml` |
| `dev` | https://dev.neo-bd.com | `.github/workflows/deploy-dev.yml` |

Only `theme/neo`, `plugins/neo-content` and `plugins/neo-pencil` are deployed. WordPress itself, other plugins, uploads and the database are not part of the upload, so text and images edited in WordPress or with the Pencil stay as they are.

## What a live deployment does

1. Checks the syntax of every PHP file.
2. Compares the live code with Git. If a file was edited directly on the server, it stops without uploading anything.
3. Uploads the code over encrypted FTPS, and removes code files that were deleted from Git.
4. Loads the main pages of the live site and fails if one is broken.

Deleted images are left on the server. An image replaced by a different one of exactly the same size in bytes is only sent by `deploy-full`.

## Running it by hand

**Actions > Deploy live website > Run workflow**, on `main`:

- `check`: compare live with Git, change nothing.
- `deploy`: the same as pushing to `main`.
- `deploy-full`: also re-upload every image, video and font.
- `pull`: save code edited on the live server to the `live-sync` branch, ready to merge into `main`.

To roll back, run `git revert <commit>` and push.

## One-time setup

In cPanel, create one FTP account per site, with its directory restricted to that site's `wp-content`. Then add its login in **Settings > Environments** on GitHub:

| Environment | Secrets |
| --- | --- |
| `production` | `LIVE_FTP_USERNAME`, `LIVE_FTP_PASSWORD` |
| `dev` | `CPANEL_FTP_HOST`, `CPANEL_FTP_PORT`, `CPANEL_FTP_USERNAME`, `CPANEL_FTP_PASSWORD` |
