# Övi-Server – kleines Image ohne Shell, nur das kompilierte Programm.
# Build-Kontext ist dieser Ordner (`server/`), Flutter wird nicht gebraucht.
FROM dart:3.14 AS build
WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN dart pub get
COPY . .
RUN dart pub get --offline && dart compile exe bin/server.dart -o /app/server

FROM scratch
# Laufzeit (libc, Zertifikate für HTTPS) aus dem offiziellen Dart-Image.
COPY --from=build /runtime/ /
COPY --from=build /app/server /app/server
# Ohne Root-Rechte.
USER 65534:65534
ENV PORT=8080
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD ["/app/server", "--healthcheck"]
CMD ["/app/server"]
