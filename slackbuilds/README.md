# SlackBuilds

Build script for [designcalc](../wasmer), a small calculator for color contrast, print sizes and rem units, on Slackware 15.0. It is built and tested with the stock Rust 1.58.1, and `sbolint` and `sbopkglint` report no problems.

```shell
cd designcalc
. ./designcalc.info && wget "$DOWNLOAD"
bash designcalc.SlackBuild
installpkg /tmp/designcalc-1.0.1-x86_64-1_SBo.tgz
```

More tools: [ArteonTools](https://arteontools.com)
