FROM debian:bookworm-slim

RUN apt-get -o Acquire::Retries=2 -o Acquire::http::Timeout=20 update \
    && apt-get -o Acquire::Retries=2 -o Acquire::http::Timeout=20 install -y --no-install-recommends ca-certificates \
    && sed -i 's|http://deb.debian.org/|https://deb.debian.org/|g' /etc/apt/sources.list.d/debian.sources \
    && apt-get -o Acquire::Retries=2 -o Acquire::https::Timeout=20 update \
    && apt-get -o Acquire::Retries=2 -o Acquire::https::Timeout=20 install -y --no-install-recommends curl git unzip \
    && rm -rf /var/lib/apt/lists/*

RUN set -eu; \
    case "$(dpkg --print-architecture)" in \
        amd64) checksum=9bc682a38a5285d5e3234fc32aba4e0b9e66dfcf75a90790a5684ca793564908 ;; \
        arm64) checksum=96839923f8e0c39e37cb3b7fffb5e3948581a41145854612b5735cd4547a03fc ;; \
        *) echo 'Arquitetura sem binário do Rill' >&2; exit 1 ;; \
    esac; \
    archive="/tmp/rill_linux_$(dpkg --print-architecture).zip"; \
    curl -fSL --retry 4 --retry-all-errors --connect-timeout 15 --max-time 180 \
        "https://cdn.rilldata.com/rill/v0.92.1/${archive##*/}" -o "$archive"; \
    printf '%s  %s\n' "$checksum" "$archive" | sha256sum -c -; \
    binary="$(unzip -Z1 "$archive" | awk '/(^|\/)rill$/ { print; exit }')"; \
    test -n "$binary"; \
    unzip -p "$archive" "$binary" > /usr/local/bin/rill; \
    chmod 0755 /usr/local/bin/rill; \
    rm "$archive"

RUN rill --version

WORKDIR /project
COPY project/ ./

EXPOSE 9009
CMD ["rill", "start", ".", "--no-open", "--pull-env=false", "--preview"]
