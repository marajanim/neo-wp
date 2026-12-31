# Live theme deploy

Pushes to `main` upload **only** `theme/neo` to the live WordPress theme folder on neo-bd.com. The workflow is `.github/workflows/deploy.yml`. You can also run it by hand: **Actions → Deploy theme to live site → Run workflow**.

The upload does not touch `wp-config.php`, plugins, uploads, WordPress core, or the database. It does not wipe the remote theme folder, and it leaves remote files that Git does not track.

Until the secrets below are added, a push to `main` fails with a clear error and uploads nothing.

## Secrets to add

In the GitHub repo: **Settings → Secrets and variables → Actions → New repository secret**.

| Secret | Required | What to put in it |
| --- | --- | --- |
| `FTP_SERVER` | Yes | FTP hostname from cPanel, often the domain or the host shown under **Configure FTP Client**. |
| `FTP_USERNAME` | Yes | FTP account username. |
| `FTP_PASSWORD` | Yes | FTP account password. |
| `FTP_REMOTE_DIR` | Yes | Server path of the live theme folder, with a trailing slash. It must end with `themes/neo/`, for example `/public_html/wp-content/themes/neo/`. If the FTP account is already limited to that folder, use `/`. |
| `FTP_PORT` | No | Leave unset for port `21` (FTP/FTPS) or `22` when using SFTP. Set it only if cPanel shows a different port. |

Optional protocol:

- Default is plain **FTP**, which works on typical cPanel hosts.
- To use encrypted FTP, add a repository **variable** (same Settings page, **Variables** tab) named `DEPLOY_PROTOCOL` with value `ftps`. Use `ftps-legacy` only if the host requires implicit FTPS.
- To use SFTP, set `DEPLOY_PROTOCOL` to `sftp`. Port `22` is used unless `FTP_PORT` is set.

`DEPLOY_PROTOCOL` can also be stored as a secret with the same name. A variable is easier to read later.

Do not commit these values. This repository is public.

## Find the FTP details in cPanel

1. Log in to cPanel for the hosting account.
2. Open **Files → FTP Accounts**.
3. Create a dedicated FTP account if you do not already have one for deploys. Limit its directory to the live theme folder when cPanel allows that, for example `public_html/wp-content/themes/neo`.
4. Next to that account, open **Configure FTP Client**. Copy:
   - **FTP Username** → `FTP_USERNAME`
   - **FTP Server** → `FTP_SERVER`
   - **FTP Port** → `FTP_PORT` only if it is not 21
5. Use the password you set for that FTP account as `FTP_PASSWORD`.
6. Confirm the theme path in **Files → File Manager**. Open `public_html/wp-content/themes/neo` (some hosts use a different document root). Put that full path in `FTP_REMOTE_DIR`, with a trailing slash.

SFTP uses the same cPanel account when SSH/SFTP is enabled for it. The SFTP port is usually 22.

## After the secrets are saved

Push to `main`, or run **Deploy theme to live site** from the Actions tab. Then hard-refresh https://neo-bd.com and confirm the change is live.

If the job fails on login, re-check the hostname, username, password, remote directory, and whether the host needs `ftps` instead of `ftp`.
