# my-project

TODO: add a short description of `my-project`.

## Development

### 1. Install Nix and enable flakes
Install Nix from the [Nix download page](https://nixos.org/download.html) and add the following to `~/.config/nix/nix.conf` (or `/etc/nix/nix.conf`):

```ini
experimental-features = nix-command flakes
```

### 2. Enter the development shell
All project tools are provided declaratively by `flake.nix`:

```bash
nix develop
```

> [!TIP]
> Install [direnv](https://direnv.net/) and run `direnv allow` once to enter the Nix dev shell automatically whenever you `cd` into this directory.

### 3. Run `just`
Run `just` to list every available command for this repository:

```bash
just
```

Typically: `just init` once, then `just start`.

## Customizing this template

Find every remaining placeholder (including hidden files):

```bash
rg -i --hidden -g '!.git' 'my-project|TODO'
```

Replace `my-project`, resolve the `TODO` markers, and remove this section once done.
