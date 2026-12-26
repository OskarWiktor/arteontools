# Static binaries from ../wasmer, one per architecture. See BUILD.md for the build commands.
FROM scratch
ARG TARGETARCH
COPY dist/designcalc-${TARGETARCH} /designcalc
USER 65532:65532
LABEL org.opencontainers.image.title="designcalc" \
      org.opencontainers.image.description="Color contrast, print sizes in pixels and rem units on the command line" \
      org.opencontainers.image.version="1.0.1" \
      org.opencontainers.image.url="https://arteontools.com" \
      org.opencontainers.image.source="https://github.com/OskarWiktor/arteontools" \
      org.opencontainers.image.licenses="MIT"
ENTRYPOINT ["/designcalc"]
CMD ["help"]
