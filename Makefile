# Shortcuts around tool/build.sh. `make apk`, `make aab ENV=prod`, `make ipa ENV=prod`
ENV ?= default
ENV_FLAG := $(if $(filter default,$(ENV)),,--env $(ENV))

.PHONY: setup get gen analyze test run apk apk-split aab ipa clean

setup: ## first-time: copy env template + fetch deps + generate l10n
	@[ -f .env ] || cp .env.example .env
	flutter pub get
	$(MAKE) gen

get:
	flutter pub get

gen: ## regenerate localizations + LocaleKeys
	flutter gen-l10n
	dart run tool/generate_locale_keys.dart

analyze:
	dart analyze

test:
	flutter test

run: ## debug run with .env
	flutter run --dart-define-from-file=.env

apk:
	tool/build.sh apk $(ENV_FLAG)

apk-split:
	tool/build.sh apk --split $(ENV_FLAG)

aab:
	tool/build.sh appbundle $(ENV_FLAG)

ipa:
	tool/build.sh ipa $(ENV_FLAG)

clean:
	flutter clean
	rm -rf dist
