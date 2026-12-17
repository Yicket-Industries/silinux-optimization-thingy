# siLinux kernel optimizer
Tailored to the uploaded Linux 7.1.8 configs and eight-thread Intel laptop. Run from the repository:
```sh
bash scripts/benchmark.sh
bash optimize-all.sh /sources/linux-7.1.8 aggressive
bash scripts/build.sh /sources/linux-7.1.8
```
Balanced: modest changes. Aggressive: additional optional debugging removal and modularization. Extreme: Intel-specific, removes some monitoring and changes timer frequency; not recommended for generic distribution builds. All profiles use the existing source .config, save a backup, resolve Kconfig and check protected settings. Kconfig may override requests. No automatic install, bootloader changes, or memory-reserve manipulation. Review the diff before building. Keep the original kernel and modules. Benchmark after boot at the same idle interval and service state; compare MemTotal as well as MemAvailable and PSS. No guaranteed RAM savings. Scripts have not been tested against the actual kernel source tree or booted.
