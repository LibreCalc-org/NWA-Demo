# NWA demo

A NumWorks external app (`.nwa`) that runs on both Epsilon and [LibreCalc](https://github.com/LibreCalc-org/OS).
It uses `eadk.h` everywhere, and lights LibreCalc's LED through `librecalc.h` only where `lc_available()`
says it exists. Start your own app from it.

| On LibreCalc | On Epsilon |
| --- | --- |
| ![The demo on LibreCalc, with keys to set the LED's color](assets/librecalc.png) | ![The demo on Epsilon, saying it has no LED API](assets/epsilon.png) |

New to this? [Your First NWA App](https://librecalc.nl/tutorials/first-nwa-app) explains what this demo does.
See also the [EADK and `librecalc.h` reference](https://librecalc.nl/reference/librecalc/eadk-api) and
[how to install apps](https://librecalc.nl/how-to/manage-apps) from a browser.

## Building

You need `arm-none-eabi-gcc` (with newlib), GNU Make, curl and Python 3 with Pillow. Installing also
needs `ld.lld` and `llvm-objcopy` (or a Rust toolchain, whose `rust-lld` and
`rust-objcopy` work too), and installing over USB needs pyusb and libusb.

```sh
make                 # build/demo.nwa, for Epsilon (nwlink) and LibreCalc
make install         # install over USB while the calculator shows Home
make dfu             # build/demo.dfu, for the bootloader's DFU mode
```

The first build downloads the LibreCalc SDK from the latest LibreCalc release into `sdk/`: the
headers, the EADK runtime `eadk.a`, `lcnwa.py` and the firmware image. `make distclean` removes it.

- `LIBRECALC_VERSION=v0.2.0` pins a release instead of the latest.
- `SDK=../LibreCalc/build/librecalc-sdk` uses one built by `make sdk` in a LibreCalc checkout.
- `EADK_INCLUDE=/path/to/the/folder/holding/eadk` builds with NumWorks' `eadk.h` instead.

Pushing a `v*` tag makes GitHub Actions attach `demo.nwa` to a release.

## License

This demo is under the Zero-Clause BSD license (0BSD), see [LICENSE](LICENSE). The SDK's
`eadk.a` is GPL-3.0-only, and installed apps have it linked in.
