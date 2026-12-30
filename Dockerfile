# The jar is the same for each platform, so the build stage runs on the native
# platform of the builder. This prevents a slow Maven run under emulation.
FROM --platform=$BUILDPLATFORM maven:3.10-eclipse-temurin-25@sha256:76d19431f9ac48f100fc7b0ba10590c643816dfbe302edc8edeca954c4772cbd AS build
WORKDIR /build
COPY pom.xml .
RUN mvn -B dependency:go-offline
COPY src ./src
RUN mvn -B -DskipTests package && \
    cp target/mock-brevo-*.jar target/mock-brevo.jar

FROM eclipse-temurin:25-jre@sha256:daac5882d913911e9e6a8636545b89fa774963a97a2f18f57825d288246ff15a
WORKDIR /app

# curl for HEALTHCHECK
RUN apt-get update && apt-get install -y --no-install-recommends curl && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /app/data && \
    groupadd --system app && useradd --system --gid app --home /app app && \
    chown -R app:app /app
USER app

COPY --from=build /build/target/mock-brevo.jar /app/mock-brevo.jar

# A new commit or version changes these args. The LABEL that uses them comes
# after the RUN and COPY lines, so those layers stay cached. CREATED changes at
# each build. It comes last, and no RUN step follows it.
ARG VERSION=""
ARG REVISION=""
ARG CREATED=""
# GitHub Packages links the image to the repo by the `source` label.
LABEL org.opencontainers.image.title="mock-brevo" \
      org.opencontainers.image.description="Local mock of the Brevo (ex-Sendinblue) transactional API for dev and integration tests. Not affiliated with Brevo SAS." \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.source="https://github.com/unibrain1/mock-brevo" \
      org.opencontainers.image.url="https://github.com/unibrain1/mock-brevo" \
      org.opencontainers.image.documentation="https://github.com/unibrain1/mock-brevo#readme" \
      org.opencontainers.image.vendor="mock-brevo contributors" \
      org.opencontainers.image.version=$VERSION \
      org.opencontainers.image.revision=$REVISION \
      org.opencontainers.image.created=$CREATED

ENV MOCK_BREVO_DB_PATH=/app/data/brevo \
    SERVER_PORT=8080 \
    JAVA_OPTS=""

EXPOSE 8080
VOLUME ["/app/data"]

HEALTHCHECK --interval=30s --timeout=3s --start-period=30s --retries=3 \
    CMD curl -fsS "http://localhost:${SERVER_PORT}/mock-status" -o /dev/null || exit 1

ENTRYPOINT ["sh", "-c", "exec java $JAVA_OPTS -jar /app/mock-brevo.jar"]
