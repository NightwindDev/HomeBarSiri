# HomeBarSiri
### Compatible with iOS 11-17.
Adds a double-tap to the homebar to invoke Type to Siri

### How to install
Head over to the [Releases](https://github.com/NightwindDev/HomeBarSiri/releases) section and download the correct `.deb` for your device. For your convenience, the rootful .deb is compiled with the old arm64e ABI.

### How to compile manually
Make sure you have [Theos](https://github.com/theos/theos) installed and configured. Refer to [Theos's arm64e Deployment page](https://theos.dev/docs/arm64e-deployment) for guidance on how to compile for older iOS versions.

Clone the repo and run the command you need:
```bash
# To build for rootful
make clean package FINALPACKAGE=1
# To build for rootless
make clean package THEOS_PACKAGE_SCHEME=rootless FINALPACKAGE=1
```

#### License
This project is licensed under [MIT](LICENSE).

###### Copyright (c) 2026 Nightwind