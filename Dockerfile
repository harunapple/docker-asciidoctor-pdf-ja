FROM ruby:3.4-alpine

RUN apk add --no-cache \
  bash ca-certificates curl git \
  graphviz openjdk21-jre fontconfig

# PlemolJP フォント設置
ARG PLEMOLJP_VERSION=v3.0.0
ARG PLEMOLJP_SHA256=52c4de59f5030caf9e3c88aa304d281c7ea987e2c30fa0441ca162eede2bff12
ARG PLEMOLJP_BASE=PlemolJP_HS_${PLEMOLJP_VERSION}
ARG PLEMOLJP_ZIP=${PLEMOLJP_BASE}.zip
ARG PLEMOLJP_URL=https://github.com/yuru7/PlemolJP/releases/download/${PLEMOLJP_VERSION}/${PLEMOLJP_ZIP}

RUN curl -L -o /tmp/${PLEMOLJP_ZIP} "${PLEMOLJP_URL}" \
  && echo "${PLEMOLJP_SHA256} /tmp/${PLEMOLJP_ZIP}" | sha256sum -c - \
  && unzip -q /tmp/${PLEMOLJP_ZIP} -d /tmp \
  && mkdir -p /usr/share/fonts/truetype/plemoljp \
  && mv /tmp/${PLEMOLJP_BASE}/PlemolJP_HS/*.ttf /usr/share/fonts/truetype/plemoljp/ \
  && rm -rf /tmp/${PLEMOLJP_BASE} /tmp/${PLEMOLJP_ZIP}

RUN fc-cache -fv

COPY LICENSES/OFL-1.1.txt /usr/share/fonts/truetype/plemoljp/OFL-1.1.txt

# Gem インストール
COPY Gemfile /opt/asciidoctor/Gemfile
WORKDIR /opt/asciidoctor
ENV BUNDLE_GEMFILE=/opt/asciidoctor/Gemfile
ENV BUNDLE_PATH=/usr/local/bundle
ENV BUNDLE_WITHOUT="development:test"
RUN gem install bundler && bundle config set without 'development test' && bundle install

# PlantUML コマンドラッパー作成 (gem 内蔵の JAR を使用)
RUN cat > /usr/local/bin/plantuml <<'EOF' && chmod +x /usr/local/bin/plantuml
#!/bin/sh
PLANTUML_JAR=$(find /usr/local/bundle -path "*/asciidoctor-diagram-plantuml-*/lib/asciidoctor-diagram/plantuml/plantuml-*.jar" | head -1)
exec java -jar "$PLANTUML_JAR" "$@"
EOF

ENV PLANTUML_LIMIT_SIZE=32768

COPY entrypoint.sh /usr/local/bin/doc-exec
RUN chmod +x /usr/local/bin/doc-exec
ENTRYPOINT ["doc-exec"]

WORKDIR /app
