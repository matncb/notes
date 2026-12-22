# SPDX-License-Identifier: GPL-3.0-or-later
# Tudo roda em Docker; a máquina só precisa de docker e make. Veja: make help
.DEFAULT_GOAL := help

export HOST_UID := $(shell id -u)
export HOST_GID := $(shell id -g)
export DEVICE CODE GRADLE_HEAP_MB GRADLE_WORKERS

RUN := docker compose run --rm builder
KEY_FILES := android/key.properties android/notes-release.jks

.PHONY: help image apk debug verify keystore backup-key pair install logs \
        test analyze doctor shell clean distclean

help: ## Mostra esta ajuda
	@awk -F ':.*## ' '/^[a-z-]+:.*## / {printf "  make %-12s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

image: ## Cria/atualiza a imagem Docker (automático nos demais alvos)
	@docker compose build

apk: image ## Compila o APK de uso (release) em dist/
	@$(RUN) apk

debug: image ## Compila o APK de depuração em dist/
	@$(RUN) debug

verify: image ## Mostra assinatura, versão e hash do APK release
	@$(RUN) verify

keystore: image ## Cria a chave de assinatura, se ainda não existir
	@$(RUN) keystore

backup-key: ## Copia a chave de assinatura para ~/notes-key-backup.tar.gz
	@umask 077; tar -czf "$(HOME)/notes-key-backup.tar.gz" $(KEY_FILES)
	@echo "Backup em $(HOME)/notes-key-backup.tar.gz: guarde em local seguro."

pair: image ## Pareia um aparelho por Wi-Fi: DEVICE=IP:PORTA CODE=123456
	@$(RUN) pair

install: image ## Instala o APK por Wi-Fi: DEVICE=IP:PORTA
	@$(RUN) install

logs: image ## Mostra os logs do app no aparelho: DEVICE=IP:PORTA
	@$(RUN) logs

test: image ## Roda os testes (T=caminho para um arquivo só)
	@$(RUN) test $(T)

analyze: image ## Análise estática do código
	@$(RUN) analyze

doctor: image ## Diagnóstico do Flutter/Android no contêiner
	@$(RUN) doctor

shell: image ## Abre um terminal no contêiner
	@$(RUN) shell

clean: image ## Apaga os arquivos de build (mantém chave e dist/)
	@$(RUN) clean

distclean: ## Apaga também a imagem e os caches Docker do projeto
	docker compose down --volumes --rmi local
	docker image rm -f notes-builder
