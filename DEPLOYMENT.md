# Dev deployment

Pushing to the `dev` branch automatically deploys the repository to `dev.neo-bd.com` over encrypted FTPS. The production domain is not included in this pipeline.

## One-time GitHub configuration

Create a dedicated cPanel FTP account whose directory is restricted to `/home4/neobd/dev.neo-bd.com/wp-content`. Then create a GitHub environment named `dev` and add these environment secrets:

- `CPANEL_FTP_HOST`: the cPanel FTP server hostname.
- `CPANEL_FTP_PORT`: the explicit FTPS port, normally `21`.
- `CPANEL_FTP_USERNAME`: the restricted deployment FTP username.
- `CPANEL_FTP_PASSWORD`: the restricted deployment FTP password.

The workflow mirrors only `theme/neo`, `plugins/neo-content`, and `plugins/neo-pencil` into the matching directories under the dev site's `wp-content`. The FTP account cannot access the production domain or other cPanel files.

The `main` branch and `neo-bd.com` are intentionally excluded.
