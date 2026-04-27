# litellm-proxy

LiteLLM proxy config encrypted with [sops](https://getsops.io/) using SSH keys.

## Setup

Enter the dev shell (provides `sops`, `age`, `litellm`):

```bash
nix develop
```

Or without nix — ensure `sops` and `litellm` are installed yourself.

## Running

```bash
./run_litellm.sh
```

API keys are stored directly in the encrypted config — no environment variables needed.

## Editing the config

Open the encrypted config in your editor — sops decrypts, you edit, it re-encrypts on save:

```bash
sops litellm_config.enc.yaml
```

On macOS this will prompt for your SSH key passphrase.

## Re-encrypting from scratch

If you've edited `litellm_config.yaml` (plaintext) and need to re-encrypt:

```bash
sops -e litellm_config.yaml > litellm_config.enc.yaml
```

## Decrypting to stdout

```bash
sops -d litellm_config.enc.yaml
```

## Adding a new machine

1. Get its SSH ed25519 public key.
2. Add it to `.sops.yaml` in the comma-separated `age:` list.
3. Re-encrypt the config to include the new recipient:

```bash
sops updatekeys litellm_config.enc.yaml
```

## Files

| File | Description |
|---|---|
| `litellm_config.yaml` | Plaintext config (**gitignored**) |
| `litellm_config.enc.yaml` | Encrypted config (committed) |
| `.sops.yaml` | Encryption rules (SSH public keys) |
| `run_litellm.sh` | Wrapper that decrypts and starts litellm |
| `flake.nix` | Dev shell with all dependencies |
