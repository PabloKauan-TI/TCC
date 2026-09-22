FROM ubuntu:24.04 AS build-env

ENV DEBIAN_FRONTEND=noninteractive
ENV FLUTTER_HOME=/opt/flutter
ENV PATH="${FLUTTER_HOME}/bin:${FLUTTER_HOME}/bin/cache/dart-sdk/bin:${PATH}"

RUN apt-get update && apt-get install -y \
    git \
    curl \
    unzip \
    xz-utils \
    zip \
    libglu1-mesa \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Flutter 3.47.2
RUN git clone --depth 1 --branch 3.47.2 \
    https://github.com/flutter/flutter.git \
    ${FLUTTER_HOME}

RUN flutter config --enable-web

RUN flutter doctor

WORKDIR /app

COPY . .

RUN flutter pub get

RUN flutter build web --release --dart-define=API_URL=http://localhost:8100/api

FROM nginx:alpine

COPY --from=build-env /app/build/web /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]