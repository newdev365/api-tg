# ==========================================
# ETAPA 1: Builder (Compilación)
# ==========================================

FROM alpine:3.19 AS builder

ARG TELEGRAM_BOT_API_VERSION=master

# dependencias de compilación
RUN apk add --no-cache \
    build-base \
    cmake \
    git \
    openssl-dev \
    zlib-dev \
    gperf \
    readline-dev \
    xz-dev \
    boost-dev \
    icu-dev \
    curl-dev \
    libzip-dev \
    json-c-dev \
    linux-headers

WORKDIR /app

# Clonamos el repositorio y compilamos
RUN git clone --recursive https://github.com/tdlib/telegram-bot-api.git \
    && cd telegram-bot-api \
    && git checkout ${TELEGRAM_BOT_API_VERSION} \
    && mkdir build \
    && cd build \
    && cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX:PATH=/usr/local .. \
    && cmake --build . --target install -j$(nproc) \
    && strip /usr/local/bin/telegram-bot-api

# ==========================================
# ETAPA 2: Runtime (Ejecución)
# ==========================================
FROM alpine:3.19

# dependencias de tiempo de ejecución necesarias
# (Se eliminó 'su-exec' porque ya no hay necesidad de cambiar de usuario)
RUN apk add --no-cache \
    openssl \
    libstdc++ \
    zlib \
    libgcc

# Creamos el directorio de datos (SIN chown)
RUN mkdir -p /data/temp

# Copiamos el binario compilado (SIN la bandera --chown=tgbot:tgbot)
COPY --from=builder /usr/local/bin/telegram-bot-api /usr/local/bin/telegram-bot-api

# Copiamos el script de inicio y le damos permisos (SIN la bandera --chown)
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# directorio de trabajo
WORKDIR /data

# Exponemos el puerto
EXPOSE 8081

# Punto de entrada
ENTRYPOINT ["/entrypoint.sh"]
CMD []
