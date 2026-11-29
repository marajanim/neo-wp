# Dev deployment

Pushing to the `dev` branch automatically deploys the repository to `dev.neo-bd.com` through cPanel Git deployment. The production domain is not included in this pipeline.

## One-time GitHub configuration

Create a GitHub environment named `dev`, then add these environment secrets:

- `CPANEL_SSH_HOST`: the cPanel server hostname.
- `CPANEL_SSH_PORT`: the SSH port, normally `22`.
- `CPANEL_SSH_USER`: `neobd`.
- `CPANEL_SSH_PRIVATE_KEY`: a private SSH key authorized for the cPanel account.
- `CPANEL_SSH_KNOWN_HOSTS`: the verified SSH host-key line for the cPanel server.

The workflow fast-forwards `/home4/neobd/repositories/neo-wp-dev` from `origin/dev`, then asks cPanel to execute the checked-in `.cpanel.yml`. That deployment file copies only the Neo theme and its two plugins into the dev WordPress installation.

The `main` branch and `neo-bd.com` are intentionally excluded.
