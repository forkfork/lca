-include config.local.mk

ROCKSPEC ?= lca-dev-1.rockspec
LUAROCKS ?= luarocks
LUA_VERSION ?= 5.5
LUA ?= lua$(LUA_VERSION)
# LuaRocks discovers headers by default; override LUA_INCDIR if needed.

.PHONY: setup-check local env rock test check eval eval-list

setup-check:
	@python3 scripts/check-lua-setup.py --lua '$(LUA)' --luarocks '$(LUAROCKS)' --lua-version=$(LUA_VERSION) $(if $(LUA_INCDIR),--lua-incdir '$(LUA_INCDIR)',)

local: setup-check
	@python3 scripts/test.py $(if $(filter 1,$(VERBOSE)),--verbose,) --label 'local lca' --command python3 scripts/local-install.py --luarocks "$(LUAROCKS)" --lua-version=$(LUA_VERSION) $(ROCKSPEC) $(if $(LUA_INCDIR),LUA_INCDIR=$(LUA_INCDIR),) $(if $(OPENSSL_DIR),OPENSSL_DIR=$(OPENSSL_DIR),)

env:
	@echo 'Run this in your shell before invoking checkout scripts directly:'
	@echo 'eval "$$($(LUAROCKS) --lua-version=$(LUA_VERSION) --local path --bin)"'

rock: setup-check
	$(LUAROCKS) --lua-version=$(LUA_VERSION) pack $(ROCKSPEC)

test:
	@eval "$$($(LUAROCKS) --lua-version=$(LUA_VERSION) path --bin)"; python3 scripts/test.py --lua '$(LUA)' $(if $(filter 1,$(VERBOSE)),--verbose,) $(TESTS)

check: local test

.PHONY: standalone-fetch standalone standalone-test portable portable-builder release-arm64
release-arm64:
	python3 scripts/release-arm64.py

portable-builder:
	docker build -t lca-builder:bookworm - < scripts/portable.Dockerfile

# Isolate all object files from the host build. Do not install release artifacts.
portable:
	@mkdir -p build/standalone/portable/archives
	docker run --rm --network none --user "$$(id -u):$$(id -g)" \
		-v "$(CURDIR):/src:ro" -v "$(CURDIR)/build/standalone/portable:/src/build/standalone" \
		-v "$(CURDIR)/build/standalone/archives:/src/build/standalone/archives:ro" \
		-e LCA_REVISION="$$(git describe --always --dirty --tags)" \
		-e LCA_RELEASE_SEQUENCE -e SOURCE_DATE_EPOCH -e LCA_UPDATE_PUBLIC_KEY \
		lca-builder:bookworm

standalone-fetch:
	python3 scripts/standalone.py fetch

LCA_BINDIR ?= $(HOME)/.local/bin

standalone: standalone-test
	@set -eu; dir="$(LCA_BINDIR)"; mkdir -p "$$dir"; \
		tmp=$$(mktemp "$$dir/.lca.XXXXXXXX"); \
		trap 'rm -f "$$tmp"' EXIT; \
		install -m 755 build/standalone/lca "$$tmp"; \
		python3 -c 'import os,sys; os.replace(*sys.argv[1:])' "$$tmp" "$$dir/lca"; \
		echo "Installed $$dir/lca"

standalone-test:
	python3 scripts/standalone.py build
	python3 tests/standalone.py build/standalone/lca

eval:
	python3 evals/run.py $(if $(SCENARIO),$(SCENARIO),all) $(if $(RUNS),--runs $(RUNS),)

eval-list:
	python3 evals/run.py --list
