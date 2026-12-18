.DEFAULT_GOAL := help

FLUTTER_BIN := $(HOME)/sdks/flutter/bin
ANDROID_SDK := $(HOME)/Android/Sdk
JDK := $(HOME)/sdks/jdk-21
KEY_DIR := $(HOME)/.android/gym-app

.PHONY: help mobile-flutter mobile-flutter-apk mobile-flutter-aab android-keystore

help:
	@echo "Kilofy — comandos locales"
	@echo ""
	@echo "  make mobile-flutter      Flutter en este repo (ARGS= pasa flags a flutter run)"
	@echo "  make mobile-flutter-apk  APK release de Android (ARGS= pasa flags a flutter build apk)"
	@echo "  make mobile-flutter-aab  App bundle (.aab) firmado para subir a Google Play"
	@echo "  make android-keystore    Crea una vez la clave de firma en $(KEY_DIR)"

mobile-flutter:
	@export PATH="$(FLUTTER_BIN):$$PATH"; \
	export ANDROID_HOME="$(ANDROID_SDK)"; \
	if [ -x "$(JDK)/bin/java" ]; then export JAVA_HOME="$(JDK)"; \
	elif [ -n "$$JAVA_HOME" ] && [ ! -x "$$JAVA_HOME/bin/java" ]; then unset JAVA_HOME; fi; \
	command -v flutter >/dev/null || { echo "No está flutter. Añádelo al PATH o instálalo en $(FLUTTER_BIN)"; exit 1; }; \
	flutter pub get && flutter run $(ARGS)

mobile-flutter-apk:
	@export PATH="$(FLUTTER_BIN):$$PATH"; \
	export ANDROID_HOME="$(ANDROID_SDK)"; \
	if [ -x "$(JDK)/bin/java" ]; then export JAVA_HOME="$(JDK)"; \
	elif [ -n "$$JAVA_HOME" ] && [ ! -x "$$JAVA_HOME/bin/java" ]; then unset JAVA_HOME; fi; \
	command -v flutter >/dev/null || { echo "No está flutter. Añádelo al PATH o instálalo en $(FLUTTER_BIN)"; exit 1; }; \
	[ -f "$(KEY_DIR)/key.properties" ] || [ -f android/key.properties ] || \
		echo "AVISO: sin clave de firma propia. Ejecuta 'make android-keystore' una vez."; \
	flutter pub get && flutter build apk --release --build-number=$$(( $$(date +%s) / 60 )) $(ARGS) && \
	echo "APK: build/app/outputs/flutter-apk/app-release.apk"

# App bundle para Google Play. Exige la clave propia: Play rechaza bundles
# firmados con la clave de debug. Esa clave es la "clave de subida" de Play.
mobile-flutter-aab:
	@export PATH="$(FLUTTER_BIN):$$PATH"; \
	export ANDROID_HOME="$(ANDROID_SDK)"; \
	if [ -x "$(JDK)/bin/java" ]; then export JAVA_HOME="$(JDK)"; \
	elif [ -n "$$JAVA_HOME" ] && [ ! -x "$$JAVA_HOME/bin/java" ]; then unset JAVA_HOME; fi; \
	command -v flutter >/dev/null || { echo "No está flutter. Añádelo al PATH o instálalo en $(FLUTTER_BIN)"; exit 1; }; \
	[ -f "$(KEY_DIR)/key.properties" ] || [ -f android/key.properties ] || \
		{ echo "Falta la clave de firma. Ejecuta 'make android-keystore' una vez y guarda copia de $(KEY_DIR)."; exit 1; }; \
	flutter pub get && flutter build appbundle --release --build-number=$$(( $$(date +%s) / 60 )) $(ARGS) && \
	echo "AAB: build/app/outputs/bundle/release/app-release.aab"

# Crea la clave de firma de release fuera del repo. Guárdala con copia de
# seguridad: sin ella, las APK nuevas no se instalan encima de las anteriores.
android-keystore:
	@set -e; \
	if [ -f "$(KEY_DIR)/key.properties" ]; then echo "Ya existe $(KEY_DIR)/key.properties"; exit 0; fi; \
	mkdir -p "$(KEY_DIR)"; chmod 700 "$(KEY_DIR)"; \
	pass=$$(head -c 24 /dev/urandom | base64 | tr -dc 'A-Za-z0-9'); \
	keytool=""; \
	for c in "$(JDK)/bin/keytool" "$${JAVA_HOME:-/nonexistent}/bin/keytool" \
		"$$(command -v keytool || true)" \
		"$$(export PATH="$(FLUTTER_BIN):$$PATH"; flutter doctor -v 2>/dev/null | sed -n 's/.*Java binary at: *\(.*\)\/java$$/\1/p' | head -n 1)/keytool" \
		"$(HOME)/android-studio/jbr/bin/keytool" /opt/android-studio/jbr/bin/keytool \
		/snap/android-studio/current/jbr/bin/keytool /usr/local/android-studio/jbr/bin/keytool; do \
		if [ -x "$$c" ] && [ ! -d "$$c" ]; then keytool="$$c"; break; fi; \
	done; \
	if [ -z "$$keytool" ]; then echo "No encuentro keytool. Pásalo con: make android-keystore JDK=/ruta/al/jdk"; exit 1; fi; \
	echo "Usando $$keytool"; \
	"$$keytool" -genkeypair -v -keystore "$(KEY_DIR)/release.jks" \
		-storetype PKCS12 -keyalg RSA -keysize 2048 -validity 10000 -alias gym \
		-storepass "$$pass" -keypass "$$pass" -dname "CN=Gym App"; \
	printf 'storeFile=release.jks\nstorePassword=%s\nkeyPassword=%s\nkeyAlias=gym\n' "$$pass" "$$pass" \
		> "$(KEY_DIR)/key.properties"; \
	chmod 600 "$(KEY_DIR)/key.properties" "$(KEY_DIR)/release.jks"; \
	echo "Clave creada en $(KEY_DIR). Haz copia de seguridad de esa carpeta."
