# syntax=docker/dockerfile:1

FROM --platform=$BUILDPLATFORM ghcr.io/openasy/base-build:0.1.0 AS build
ARG TARGETARCH
COPY . .
# VictoriaTraces for the platform being built, checked against the checksum pinned in the script (ADR 0027, 0064).
RUN --mount=type=cache,target=/root/.npm node scripts/victoriatraces.ts linux "$TARGETARCH" /app/vendor \
  && openasy-build vendor/victoria-traces

# Node runs the TypeScript sources directly; only production dependencies are copied. VictoriaTraces is one static
# binary, so the image needs nothing else (ADR 0064).
FROM ghcr.io/openasy/base:0.1.0
COPY --from=build /out /
# SQLite and VictoriaTraces' storage live in /data, and nothing else is written, so the root filesystem can be
# read-only (ADR 0022).
ENV TRACES_DATA=/data
VOLUME /data
EXPOSE 8080
