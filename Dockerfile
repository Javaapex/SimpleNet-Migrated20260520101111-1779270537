FROM maven:3.9.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY . .
RUN mvn -q -B -Dmaven.test.skip=true clean package
RUN set -eux; \
    JAR_PATH=""; \
    for CANDIDATE in $(find /app -type f -name '*.jar' ! -name '*-sources.jar' ! -name '*-javadoc.jar' ! -path '*/archive-tmp/*' ! -path '*/surefire/*' ! -path '*/failsafe/*'); do \
      if unzip -p "$CANDIDATE" META-INF/MANIFEST.MF 2>/dev/null | tr -d '\r' | grep -Eq '^(Main-Class|Start-Class):'; then \
        JAR_PATH="$CANDIDATE"; \
        break; \
      fi; \
    done; \
    test -n "$JAR_PATH" || { echo 'No executable jar found (missing Main-Class/Start-Class in manifest)'; exit 1; }; \
    cp "$JAR_PATH" /app/app.jar

FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=build /app/app.jar /app/app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
