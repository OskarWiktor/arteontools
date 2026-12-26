# Building the image

```shell
cd ../wasmer
cargo build --release --target x86_64-unknown-linux-musl
CARGO_TARGET_AARCH64_UNKNOWN_LINUX_MUSL_LINKER=rust-lld cargo build --release --target aarch64-unknown-linux-musl
cd ../container
mkdir -p dist
cp ../wasmer/target/x86_64-unknown-linux-musl/release/designcalc dist/designcalc-amd64
cp ../wasmer/target/aarch64-unknown-linux-musl/release/designcalc dist/designcalc-arm64
docker build --build-arg TARGETARCH=amd64 -t designcalc .
```
