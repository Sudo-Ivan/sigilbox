FROM cgr.dev/chainguard/wolfi-base:latest AS build

USER root
RUN apk add --no-cache bash ca-certificates curl git unzip xz
RUN git clone --depth 1 --branch stable https://github.com/flutter/flutter.git /opt/flutter \
    && mkdir -p /opt/pub-cache /src \
    && chown -R 65532:65532 /opt/flutter /opt/pub-cache /src

ENV PATH="/opt/flutter/bin:${PATH}" \
    FLUTTER_SUPPRESS_ANALYTICS=true \
    CI=true \
    PUB_CACHE=/opt/pub-cache \
    HOME=/tmp

USER 65532
RUN git config --global --add safe.directory /opt/flutter \
    && flutter config --no-analytics --no-cli-animations \
    && flutter precache --web

WORKDIR /src
COPY --chown=65532:65532 pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY --chown=65532:65532 . .
RUN flutter build web --release --csp --no-web-resources-cdn --no-source-maps --web-content-hash

FROM cgr.dev/chainguard/nginx:latest

ARG VERSION=0.1.0
LABEL org.opencontainers.image.title="Sigilbox" \
      org.opencontainers.image.source="https://github.com/Sudo-Ivan/sigilbox" \
      org.opencontainers.image.licenses="Apache-2.0" \
      org.opencontainers.image.version="${VERSION}"

COPY packaging/nginx/nginx.conf /etc/nginx/nginx.conf
COPY packaging/nginx/default.conf /etc/nginx/conf.d/nginx.default.conf
COPY --from=build --chown=65532:65532 /src/build/web /usr/share/nginx/html

EXPOSE 8080
