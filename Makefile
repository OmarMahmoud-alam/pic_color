# Shortcuts around tool/build.sh. `make apk`, `make apk-split`, `make aab`, `make ipa`

.PHONY: setup get gen analyze test run apk apk-split aab ipa clean

setup: ## first-time: fetch deps + generate l10n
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

run:
	flutter run

apk:
	tool/build.sh apk

apk-split:
	tool/build.sh apk --split

aab:
	tool/build.sh appbundle

ipa:
	tool/build.sh ipa

clean:
	flutter clean
	rm -rf dist
