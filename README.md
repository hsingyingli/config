# config

前置需求：已安裝 [Homebrew](https://brew.sh)。以下指令在 macOS 預設的 zsh 中執行。

## 1. Fish shell

### 安裝

```sh
brew install fish
```

### 設為預設 shell

```sh
# 將 fish 加入允許的 shell 清單
echo "$(which fish)" | sudo tee -a /etc/shells

# 切換預設 shell
chsh -s "$(which fish)"
```

重開 terminal 後確認：

```sh
echo $SHELL
```

### 套用本 repo 的設定（選用）

```sh
mkdir -p ~/.config
cp -R fish ~/.config/

# 安裝 fisher，再依 fish_plugins 安裝所有外掛（z、bass、nvm.fish、dracula、sdkman-for-fish）
fish -c "curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher update"
```

外掛檔案與 `fish_variables` 不放在 repo 中（見 `.gitignore`），一律由 fisher 與 fish 自行產生。
只屬於某台電腦的設定請放在 `~/.config/fish/config-local.fish`，`config.fish` 會自動載入它，且不會被提交。

## 2. tmux

### 安裝

```sh
brew install tmux
```

### 套用本 repo 的設定（選用）

```sh
cp tmux/.tmux.conf ~/
```

## 3. Ghostty

### 安裝

```sh
brew install --cask ghostty
```

或從 [官網](https://ghostty.org/download) 下載 `.dmg`，拖曳到「應用程式」資料夾。

### 套用本 repo 的設定（選用）

```sh
mkdir -p ~/.config/ghostty
cp ghostty/config ~/.config/ghostty/
```

重開 Ghostty（或按 `cmd+shift+,` 重新載入設定）即可生效。

## 4. Rex

### 套用本 repo 的設定（選用）

```sh
mkdir -p ~/.config/rex
cp rex/init.lua ~/.config/rex/
rex config check && rex config reload
```
