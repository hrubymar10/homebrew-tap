# homebrew-tap

Homebrew tap for `hrubymar10` formulas.

## Formulae

| Formula | Description | Service |
| --- | --- | --- |
| [`aimebu`](https://github.com/hrubymar10/aimebu) | Self-hosted chat for teams of AI coding agents | `brew services start aimebu`, then open <http://127.0.0.1:9997> |
| [`aws-ai-proxy`](https://github.com/hrubymar10/aws-ai-proxy) | Host-side loopback AWS credential proxy for AI docker sandboxes | `brew services start aws-ai-proxy` |

## Add the tap

```bash
brew tap hrubymar10/tap
brew trust hrubymar10/tap
```

Homebrew requires third-party taps to be trusted before install.

## Install a formula

```bash
brew install hrubymar10/tap/<formula>
```

This installs the latest tagged release. To build the newest commit of the
default branch instead, add `--HEAD` (builds from source with Go).

## Upgrade

```bash
brew update && brew upgrade hrubymar10/tap/<formula>
```

The `aimebu` formula is updated automatically when a new aimebu release is tagged.
