# Byepervisor Reborn Loader

PS5 payload: defeats HV XOM/NPT gates on wake, enters rest mode automatically.

## Build

PS5 payload SDK, GNU make, `xxd` (arm64 Mac: add `/opt/homebrew/opt/llvm/bin` to `PATH`).

```sh
export PS5_PAYLOAD_SDK=/opt/ps5-payload-sdk
make clean && make -j4
```

Output: `bin/byeepervisor-reborn-loader.elf`. Makefile flags are load-bearing — don't change without re-testing rest+wake.

## Run

1. Cold boot (stale SAVE state refuses arm; reboot clears it).
2. Load the ELF. Console enters rest mode itself. Wake with the power button.

## Firmware

- **Proven: 10.40 only.**
- Attempted by code path, untested: 10.00/10.01/10.20/10.60, 11.00-11.60.
- Not armed: 8.x/9.x, 12.xx/13.xx.

## Release binary

`release/byeepervisor-reborn-loader-1040.elf` — sha256 `a6c7c536b98143f62e48e8345a90b18e749cebbe29f18db7c3000f2e3341fb9a`

## Credits

GPLv3 (see `LICENSE`). Derivative stand, not the main ps5-linux loader.

Based on [ps5-linux/ps5-linux-loader](https://github.com/ps5-linux/ps5-linux-loader) by [TheOfficialFloW](https://github.com/TheOfficialFloW) and contributors, [PS5Dev/Byepervisor-Reborn](https://github.com/PS5Dev/Byepervisor-Reborn), and soniciso1's `startup_mp` writeup. Thanks to all authors.
