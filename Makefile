WIN_TARGET := x86_64-pc-windows-msvc
WIN_DIST_DIR := dist/mailman-windows
WIN_BIN := target/$(WIN_TARGET)/release/mailman.exe
WIN_DIST_ZIP := dist/mailman-windows.zip

.PHONY: package-windows package-deb install-ubuntu

package-windows: ## Pacote .zip do mailman p/ Windows (apaga dist e regera)
	@command -v cargo-xwin >/dev/null 2>&1 || \
		(echo "Instalando cargo-xwin..." && cargo install cargo-xwin)
	@rustup target list --installed | grep -q '^$(WIN_TARGET)$$' || \
		rustup target add $(WIN_TARGET)
	@command -v zip >/dev/null 2>&1 || \
		(echo "Instale 'zip' (sudo apt install zip)" && exit 1)
	# CRT estática (+crt-static) para não depender do Visual C++ Redistributable
	# na máquina Windows de destino. cargo-xwin baixa o SDK/CRT da MSVC e
	# cross-linka sem precisar de mingw nem de Windows de verdade.
	RUSTFLAGS="-C target-feature=+crt-static" \
		cargo xwin build --release --target $(WIN_TARGET)
	@rm -rf dist
	@mkdir -p $(WIN_DIST_DIR)
	@cp $(WIN_BIN) $(WIN_DIST_DIR)/
	# templates/ é lida em runtime por caminho relativo ao CWD (main.rs);
	# duplo-clique no .exe já usa a própria pasta como CWD, então basta
	# manter a mesma estrutura de pastas ao lado do binário.
	@cp -r templates $(WIN_DIST_DIR)/
	@test -f $(WIN_DIST_DIR)/templates/mailman.xml || \
		(echo "ERRO: templates/mailman.xml não foi copiado - pacote incompleto" && exit 1)
	@test -f $(WIN_DIST_DIR)/templates/style.gss || \
		(echo "ERRO: templates/style.gss não foi copiado - pacote incompleto" && exit 1)
	@test -f $(WIN_DIST_DIR)/templates/script.lua || \
		(echo "ERRO: templates/script.lua não foi copiado - pacote incompleto" && exit 1)
	@printf 'Descompacte e rode mailman.exe (duplo-clique).\r\n' > $(WIN_DIST_DIR)/LEIA-ME.txt
	@cd dist && zip -qr mailman-windows.zip mailman-windows
	@echo "Pacote Windows gerado:"
	@ls -lh $(WIN_DIST_ZIP)

package-deb: ## Gera pacote .deb do mailman (bin + templates + .desktop + ícone)
	@command -v cargo-deb >/dev/null 2>&1 || \
		(echo "Instalando cargo-deb..." && cargo install cargo-deb)
	cargo deb

install-ubuntu: package-deb ## Gera e instala o .deb (aparece no menu de aplicativos)
	sudo dpkg -i target/debian/mailman_*.deb
