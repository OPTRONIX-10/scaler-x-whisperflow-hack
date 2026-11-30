# Citizen app and dashboard, served together with the API on one port.

FROM debian:bookworm-slim AS citizen
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git unzip xz-utils \
    && rm -rf /var/lib/apt/lists/*
RUN git clone -q --depth 1 -b 3.47.9 https://github.com/flutter/flutter.git /flutter
ENV PATH="/flutter/bin:${PATH}"
RUN flutter config --no-analytics && flutter precache --web
ADD https://github.com/OPTRONIX-10/bolkar_mobile.git#master /src
WORKDIR /src
# An empty API_URL means "the same address this page came from".
RUN flutter pub get --enforce-lockfile \
    && flutter build web --release --no-web-resources-cdn --no-wasm-dry-run --dart-define=API_URL=
COPY bundle-fonts.sh /usr/local/bin/
RUN cd build/web && sh /usr/local/bin/bundle-fonts.sh

FROM node:22-alpine AS officials
ADD https://github.com/OPTRONIX-10/bolkar_web.git#master /src
WORKDIR /src
ENV VITE_API_URL=""
RUN npm ci && npm run build -- --base=/officials/

FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=citizen /src/build/web /srv/citizen
COPY --from=officials /src/dist /srv/officials
EXPOSE 3000
