# dotfiles

Bash / Neovim / tmux / lazygit / Git / Claude Code などの個人設定をまとめたリポジトリです。  
WSL2 上の Linux 環境を主な想定としていますが、Linux 単体でも利用できます。

## 含まれる設定

| 対象 | 配置 | リンク先 |
|------|------|----------|
| Bash | `bash/` | `~/.bashrc`, `~/.profile`, `~/.bash_logout`（`GIT_CONFIG_GLOBAL` 等は `bash/.bash_env.sh`） |
| Neovim | `nvim/` | `~/.config/nvim` |
| Claude Code | `.claude/` | `~/.claude/`（`CLAUDE.md`, `settings.json`, `keybindings.json`, `hooks/`） |
| tmux | `tmux/` | `~/.config/tmux/tmux.conf` |
| lazygit | `lazygit/` | `~/.config/lazygit/config.yml` |
| lazydocker | `lazydocker/` | `~/.config/lazydocker/config.yml` |
| sqlmux | `sqlmux/` | `~/.config/sqlmux/`（`config.toml`, `keymaps.toml`, `themes/`, `layouts/`） |
| Podman | `containers/` | `~/.config/containers/containers.conf` |
| Git | `git/` | `GIT_CONFIG_GLOBAL` 経由で読み込み |
| Windows Terminal | `terminal/` | WSL 利用時のみ自動生成 |

## 前提環境

- **OS**: WSL2 + Ubuntu 24.04 推奨（Windows Terminal 連携を使う場合）
- **シェル**: Bash

## 1. 依存ツールのインストール

Ubuntu / WSL の例:

```bash
sudo apt update
sudo apt install -y \
  git tmux keychain bash-completion curl unzip jq
```

以下は apt にない、またはバージョンが古い場合があります。必要に応じて [GitHub Releases](https://github.com/) などから `~/.local/bin` に配置してください。  
特に **Neovim** は apt の版が古いため（Ubuntu 24.04 では 0.9 系）、GitHub Releases からの導入を推奨します。

| ツール | 用途 |
|--------|------|
| **Neovim** 0.11 以上 | エディタ本体（プラグイン管理: lazy.nvim）。`vim.lsp.enable` など 0.11 の API を使用 |
| **tmux** 3.1 以上 | ターミナル multiplexer（`bind -N` を使用） |
| **lazygit** | tmux から `G` で起動（`display-popup` 内に表示） |
| **gum** | lazygit の `Ctrl-g`（Claude によるコミットメッセージ生成）の選択 UI |
| **jq** | 上記の候補 JSON の解析、tmux 使用量表示の statusLine スクリプト（apt の `jq` で可） |
| **Claude Code**（`claude` コマンド） | 上記で `claude -p` により候補を生成（事前にログイン済みであること）。tmux の使用量表示は statusLine 経由で利用 |
| **eza** | `ls` / `ll` / `la` エイリアス |
| **curl** | Neovim プラグイン rest.nvim（HTTP クライアント） |
| **unzip** | [sqls](https://github.com/sqls-server/sqls) バイナリ展開（SQL LSP、任意） |
| **sqls**（任意） | PostgreSQL 向け SQL LSP のバイナリ。Neovim 側の設定は現在削除済み（後述） |
| **podman** | OCI コンテナ（TS / C# 向け LSP 用 devcontainer、lazydocker 連携） |
| **lazydocker** | tmux から `D` で起動（Podman の API 経由） |
| **sqlmux** | tmux から `S` で起動する TUI SQL クライアント（任意。`~/.local/bin/sqlmux` に配置） |
| **podman-docker**（任意） | `docker` コマンドを Podman 互換 CLI として使う（`apt install podman-docker`）。`bash/.bash_aliases` の `alias docker="podman"` でも `docker` は `podman` に置き換わります |
| **Docker Compose v2** | Go 版 Compose（`podman compose` 用。apt の Python v1 ではなく GitHub バイナリを推奨） |

### Podman（rootless）と lazydocker

コンテナランタイムは **Docker Desktop / dockerd ではなく Podman（rootless）** を想定しています。

#### インストールと socket

```bash
sudo apt install -y podman podman-docker   # docker 互換 CLI が不要なら podman のみ
systemctl --user enable --now podman.socket
```

rootless の API socket は `${XDG_RUNTIME_DIR}/podman/podman.sock`（例: `/run/user/1000/podman/podman.sock`）です。

#### Bash との連携（`bash/.bashrc` / `bash/.bash_prompt`）

| 設定 | 内容 |
|------|------|
| `DOCKER_HOST` | 上記 socket が存在するとき `unix://…/podman.sock` を export（**対話シェルのみ**。`.bashrc` 先頭で非対話シェルは読み込まない） |
| `PODMAN_COMPOSE_PROVIDER` | `~/.local/bin/docker-compose`（Go 版 Compose v2 バイナリ。apt の v1 `/usr/bin/docker-compose` より優先） |
| プロンプト | `/run/.containerenv` があると `[container]`（`CONTAINER_NAME` 設定時は `[<名前>]`）、WSL なら `[WSL]`、それ以外は `[host]` |
| keychain | コンテナ内（`/run/.containerenv`）では SSH 鍵の keychain 読み込みをスキップ |

`lazydocker` は Docker API 互換クライアントのため、**対話シェルで `DOCKER_HOST` が設定された状態**で使います（tmux の `D` も同様）。

```bash
# 対話シェルで .bashrc 読み込み後
echo "$DOCKER_HOST"
podman ps
podman run --rm docker.io/library/hello-world   # 動作確認
```

`docker` コマンドは `bash/.bash_aliases` で `podman` のエイリアスになっています。  
`docker compose` は **Podman の `compose` サブコマンド**（外部 Compose バイナリを呼び出す）として動き、`podman compose` と同等です。Docker Desktop の Compose プラグイン（`~/.docker/cli-plugins`）は、いまの `docker`→`podman` ラッパーでは使いません。

`.profile` からは Docker Desktop 向けの `DOCKER_CONFIG` export を削除しています（Podman では不要）。

#### Docker Compose（Go 版 v2 系）

Ubuntu apt の **`docker-compose`（Python v1）** は使わず、[Compose Releases](https://github.com/docker/compose/releases) から standalone バイナリを `~/.local/bin` に置きます（`bash/.bash_env.sh` で PATH 先頭）。  
Podman 4.x との相性を考え、**v2.40.3 など v2 系**を推奨します（v5 系は Podman を新しくする場合の候補）。

```bash
COMPOSE_VERSION=v2.40.3
mkdir -p ~/.local/bin
curl -fsSL \
  "https://github.com/docker/compose/releases/download/${COMPOSE_VERSION}/docker-compose-linux-x86_64" \
  -o ~/.local/bin/docker-compose
chmod +x ~/.local/bin/docker-compose
docker-compose version   # Docker Compose version v2.40.3
```

任意で apt の v1 を外す（PATH 競合の防止）:

```bash
sudo apt remove docker-compose
```

`podman compose` 実行時の `>>>> Executing external compose provider ...` 警告は、**Podman 4.9 では環境変数では消せません**。  
`containers/containers.conf` で `compose_warning_logs = false` を設定し、`symlink.sh` で `~/.config/containers/containers.conf` にリンクします（§4 参照）。

Compose バイナリのパスは `.bashrc` の `PODMAN_COMPOSE_PROVIDER` で指定しています。conf の `compose_providers` に寄せる場合は、どちらか一方に揃えてください（env が優先されます）。

#### 非対話シェル・スクリプト

cron や CI から Docker API 互換クライアントを使う場合は、自分で export してください。

```bash
export DOCKER_HOST="unix://${XDG_RUNTIME_DIR}/podman/podman.sock"
```

### sqls（SQL Language Server）のインストール（任意）

Mason の `sqls` パッケージは Go が必要なため、**GitHub のビルド済みバイナリ**を `~/.local/bin` に置きます（`bash/.bash_env.sh` で PATH に含まれます）。

```bash
mkdir -p ~/.local/bin
tmpdir=$(mktemp -d)
curl -fsSL -o "$tmpdir/sqls-linux.zip" \
  https://github.com/sqls-server/sqls/releases/download/v0.2.48/sqls-linux-0.2.48.zip
unzip -o "$tmpdir/sqls-linux.zip" -d "$tmpdir"
install -m 755 "$tmpdir/sqls" ~/.local/bin/sqls
rm -rf "$tmpdir"
sqls --version
```

バージョン更新時は同手順で `~/.local/bin/sqls` を上書きしてください。

> **注意**: 現在 `nvim/lua/plugins/mason-lspconfig.lua` に `vim.lsp.enable("sqls")` は残っていますが、sqls 用の接続設定（`after/lsp/sqls.lua`、`sqls-config.lua` など）は削除済みです。SQL LSP を使うには設定の復元が必要です（§9 の「SQL LSP」参照）。

## 2. リポジトリのクローン

`~/.config/dotfiles` にクローンします。

```bash
mkdir -p ~/.config
git clone <リポジトリURL> ~/.config/dotfiles
```

## 3. ユーザー固有の設定

### Git ユーザー情報

```bash
cp ~/.config/dotfiles/git/config.local.example ~/.config/dotfiles/git/config.local
```

`git/config.local` を編集して、名前とメールアドレスを設定します。

```gitconfig
[user]
  name = Your Name
  email = you@example.com
```

このファイルは `.gitignore` 対象のため、リポジトリには含まれません。

### WSL / Windows ユーザー名（任意）

`bash/.bash_user.sh` が Windows ユーザー名と WSL ユーザー名を自動検出します（`.bashrc` 先頭で読み込み）。  
検出できない場合は、ファイル内のコメントを参考に直接指定してください。

```bash
# bash/.bash_user.sh 内の例
# WIN_USER=<Your Windows Username>
# WSL_USER=<Your WSL Username>
```

機械ごとの上書きは、`bash/.bash_user.sh` を直接編集するか、必要なファイルを `.bashrc` から `source` してください。`.gitignore` は `**/*.local` と `scripts/user.local.sh` のみ除外しており、`.bashrc` は `*.local` を自動では読み込みません。  
`scripts/symlink.sh` の Windows Terminal 生成も `WIN_USER` / `WSL_USER` を使います（実行前にログインシェル相当の環境変数が必要な場合は `source ~/.bashrc` 後に symlink を実行）。

## 4. シンボリックリンクの作成

設定ファイルをホームディレクトリへリンクします。

```bash
source ~/.config/dotfiles/scripts/symlink.sh
```

このスクリプトは以下を行います。

- `~/.bashrc`, `~/.profile` などを `bash/` にリンク
- `~/.config/nvim` を `nvim/` にリンク
- `~/.claude/` を作成し、`CLAUDE.md` / `settings.json` / `keybindings.json` / `hooks/` を `.claude/` にリンク
- `~/.config/tmux/tmux.conf` を `tmux/tmux.conf` にリンク（`colors.conf` は `tmux.conf` から source。TPM 等のプラグインマネージャは未使用）
- `~/.config/lazygit/config.yml` をリンク
- `~/.config/lazydocker/config.yml` をリンク
- `~/.config/sqlmux/` の `config.toml` / `keymaps.toml` / `themes` / `layouts` をリンク（`connections.toml` はリポジトリ管理外）
- `~/.config/containers/containers.conf` を `containers/containers.conf` にリンク（Podman / Compose 警告抑制）
- WSL 利用時: Windows Terminal の `settings.json` をテンプレートから生成

既存の実ファイル・実ディレクトリは置き換えません（リンクのみ作成・更新）。

設定を更新したあと再リンクする場合:

```bash
updatesymlink   # エイリアス（.bash_aliases で定義）
```

## 5. シェルの再読み込み

```bash
source ~/.profile
# または新しいターミナルを開く
```

## 6. Neovim の初回起動

```bash
nvim
```

初回起動時に [lazy.nvim](https://github.com/folke/lazy.nvim) が自動インストールされ、  
`lazy-lock.json` に記載されたプラグインがダウンロードされます。  
[mason-tool-installer.nvim](https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim) 経由で **Mason** に `lua_ls`・`stylua` が入ります。Podman コンテナ内で Node.js がある場合は `tailwindcss-language-server` と `vtsls`、.NET SDK がある場合は `csharpier` も追加されます（`oxfmt`・`oxlint` は Mason 対象外。後述）。

コンテナ内では `lazy-lock.json` をデータディレクトリにコピーして使い、プラグインの更新チェックは行いません（`config/lazy.lua`）。

Treesitter パーサーのインストール（`sql` 含む）にも数分かかることがあります。

### HTTP クライアント（rest.nvim）

[rest.nvim](https://github.com/rest-nvim/rest.nvim) で `.http` ファイルから API リクエストを送れます。  
設定は `nvim/lua/plugins/rest-nvim.lua`、Treesitter の `http` パーサーは `nvim/lua/plugins/nvim-treesitter.lua` で初回起動時にインストールされます。

| 要件 | 内容 |
|------|------|
| Neovim | 0.10.1 以上（rest.nvim 公式要件。本リポジトリ全体では 0.11 以上が必要） |
| 外部コマンド | `curl`（リクエスト実行に必須） |
| プラグイン依存 | `plenary.nvim`、`nvim-nio`、`fidget.nvim`、`lua-mimetypes`、`xml2lua`、`nvim-treesitter`（`http` パーサー） |

`.http` バッファ（filetype `http`）を開くと lazy.nvim が rest.nvim を読み込みます。

#### 主な操作

| 操作 | 説明 |
|------|------|
| `<leader>rr` | カーソル下のリクエストを実行（`:belowright horizontal Rest run`） |
| `:Rest run` | 同上 |
| `:Rest last` | 直前のリクエストを再実行 |
| `:Rest open` | 結果ペインを開く |
| `:Rest env select` | 現在の `.http` に紐付ける `.env` を選択 |
| `:Rest env show` | 登録済みの `.env` を表示 |

結果バッファでは `H` / `L` で結果ペインを切り替えられます（rest.nvim デフォルト）。

#### 環境変数（`.env`）

`vim.g.rest_nvim.env.enable = true` のため、プロジェクト直下からファイル名が `.*%.env.*` にマッチするファイルを探して変数を読み込みます（例: `.env`, `dev.env`）。  
HTTP ファイル内では `{{HOST}}` のように参照できます。紐付けを明示したい場合は `:Rest env select` または `:Rest env set {path}` を使います。

#### 設定の要点

- レスポンス body はフックで `gq` フォーマット有効（`response.hooks.format = true`）
- Cookie は rest.nvim のデータディレクトリに保存（デフォルト動作）
- ログレベルは `_log_level = "DEBUG"`（トラブル時は `:Rest logs` で確認）

`.http` ファイルの書き方は [IntelliJ HTTP Client 構文](https://www.jetbrains.com/help/idea/http-client-in-product-code-editor.html) に準じます。最小例:

```http
GET https://httpbin.org/get
Accept: application/json
```

カーソルをリクエスト行に置き `<leader>rr` で実行すると、下に水平分割された結果ウィンドウにステータス・統計・ body が表示されます。

### LSP / Formatter / Lint（Podman コンテナ）

TypeScript / C# 向けの LSP・フォーマッタ・Lint は、**Node.js と .NET SDK を Podman（OCI）コンテナ内に置き、Neovim もコンテナ内で使う**前提で設定しています。  
WSL ホスト上の Neovim から、コンテナ内の Node.js / .NET SDK を直接使うことはできません。

環境判定は `nvim/lua/config/lsp-env.lua` が行います。

| 関数 | 意味 |
|------|------|
| `in_container()` | `/.dockerenv`、`/run/.containerenv`、または `DEVCONTAINER=true` |
| `typescript_lsp_available()` | コンテナ内かつ `node` が PATH にある |
| `dotnet_lsp_available()` | コンテナ内かつ `dotnet` が PATH にある |

Bash の `[container]` 表示と keychain スキップは **`/run/.containerenv` のみ**（`bash/.bash_prompt` / `bash/.bashrc`）。

| 環境 | 動作 |
|------|------|
| WSL ホスト | TS/C# 向けプラグインは読み込まない（`cond` で無効）。Mason は `lua_ls` / `stylua` のみ |
| Podman コンテナ（Node.js あり） | `vtsls`（mason-lspconfig で自動有効化）、`tailwindcss-language-server`、Vite+ 同梱の `oxfmt` / `oxlint`（`nvim/lua/config/viteplus-oxc.lua`） |
| Podman コンテナ（.NET SDK あり） | [easy-dotnet.nvim](https://github.com/GustavEikaas/easy-dotnet.nvim)（LSP 有効）、`csharpier`（保存時整形） |

#### ツール一覧

| 種類 | ツール | Neovim 連携 | バイナリの所在 |
|------|--------|-------------|----------------|
| LSP | TypeScript | vtsls（`nvim/after/lsp/vtsls.lua`、mason-lspconfig で自動有効化） | コンテナ内 Node.js（Mason が vtsls を導入） |
| LSP | C# | easy-dotnet.nvim（内蔵 LSP） | コンテナ内 .NET SDK |
| Formatter | Lua | conform.nvim + `stylua` | Mason |
| Formatter | JS/TS/JSON 等 | conform.nvim + `oxfmt` | `node_modules/vite-plus/node_modules/.bin/oxfmt` |
| Linter | JS/TS | nvim-lint + `oxlint` | `node_modules/vite-plus/node_modules/.bin/oxlint` |
| Formatter | C# | conform.nvim + `csharpier`（`nvim/lua/plugins/conform.lua`） | Mason（.NET SDK がある環境のみ） |
| Mason LSP | Tailwind CSS / vtsls | mason-lspconfig（自動 enable） | Mason（コンテナ + Node.js 時のみ ensure） |

JS/TS の `oxfmt` / `oxlint` は **Mason では入れません**。プロジェクトに `vite-plus` が `node_modules` にあり、`vite.config.ts` または `package.json` を root として解決できるときだけ conform / nvim-lint が動きます。  
`mason-lspconfig` の `automatic_enable` では **`oxlint` のみ**除外しています（LSP として attach させないため。Lint は nvim-lint が担当）。

ホストの Bash では、`~/.local/share/vite-plus/env` があると `.bashrc` が source します（フロントエンド用 Vite+ 環境。任意）。

#### コンテナ側で必要なもの

**TypeScript / Vite+ 向け**

- Node.js / npm（PATH に通す）
- 各プロジェクトで `npm install`（`typescript` を devDependency に含めること）
- Vite+ プロジェクトでは `node_modules/vite-plus` 経由で `oxfmt` / `oxlint` が使えること

**C# 向け**

- .NET SDK（easy-dotnet の LSP と csharpier の実行に必要）
- `.sln` / `.slnx` / `.csproj` が存在するプロジェクト

#### ホスト側の挙動

WSL ホストでは Neovim の起動エラーは出ません。  
TS/JS をコンテナ外で開いた場合、format / lint は条件を満たさないためスキップされます（通知が出ることがあります）。

#### コンテナ内での確認

```vim
:checkhealth        " 起動時エラーがないか
:Mason              " lua_ls, stylua, vtsls, tailwindcss-language-server, csharpier（Node / .NET あり時）など
:LspInfo            " TS → vtsls / C# → easy-dotnet LSP
:ConformInfo        " oxfmt（Vite+ プロジェクト）, csharpier が available か
```

#### その他の Neovim 挙動（dotfiles 側）

| 機能 | 設定 |
|------|------|
| クリップボード | tmux 内は OSC52 + `unnamedplus`（tmux の `allow-passthrough`）、WSL 単体は `clip.exe` / PowerShell `Get-Clipboard`（`nvim/lua/config/clipboard.lua`） |
| 保存時フォーマット | `BufWritePre` で conform.nvim が整形。リントエラーのあるバッファは整形をスキップして警告（`nvim/lua/plugins/conform.lua`） |
| IME 自動オフ | 挿入・置換モード以外へ切り替えたとき `scripts/zenhan-off.sh` を実行（`nvim/lua/config/zenhan.lua`。zenhan 配置時） |
| Telescope | `bin` / `obj` を常に検索対象から除外（`nvim/lua/plugins/telescope.lua`） |
| スワップファイル | 無効（`nvim/lua/config/options.lua` で `swapfile = false`） |
| フォーカス喪失時 | UI を dim（`config/focus-dim.lua`、NvimTree の背景も同期） |
| VSCode-neovim | VSCode 上で開いた場合は一部のプラグインと設定を読み込まない（`nvim/lua/config/vscode-overrides.lua` は vscode.nvim 用の色上書き） |

### Markdown プレビュー（mdkite）

[mdkite.nvim](https://github.com/selimacerbas/mdkite.nvim) で `.md` をブラウザにリアルタイム表示します（Mermaid・KaTeX・スクロール同期）。  
npm や Node.js は不要です。設定は `nvim/lua/plugins/mdkite.lua` にあり、依存の `kitehost.nvim` も lazy.nvim が入れます。

| キー | コマンド | 説明 |
|------|----------|------|
| `<leader>ms` | `:MdKite start` | プレビューを開始（ブラウザを開く） |
| `<leader>mr` | `:MdKite refresh` | プレビューを再描画 |
| `<leader>mS` | `:MdKite stop` | プレビューを停止 |

ブラウザは `/mnt/c/Windows/explorer.exe` 経由で開くため、WSL 前提です。テーマは dark。

## 7. tmux の初回起動

```bash
tmux
# または
tmux -f ~/.config/dotfiles/tmux/tmux.conf
```

TPM 等のプラグインマネージャは使わず、`tmux.conf` と `colors.conf` のみで構成しています。

主な操作（プレフィックスは `Ctrl-t`。デフォルトの `Ctrl-b` ではありません）:

| 操作 | キー |
|------|------|
| ペイン移動 | `Ctrl-h` / `Ctrl-j` / `Ctrl-k` / `Ctrl-l`（ウィンドウ最大化中は無効） |
| 垂直分割 | プレフィックス + `V`（コンテナ内で開いたペインでは、同じコンテナ内に分割） |
| 水平分割 | プレフィックス + `H`（同上） |
| ペインリサイズ | プレフィックス + `h` / `j` / `k` / `l` |
| lazygit | プレフィックス + `G`（`display-popup` で表示） |
| lazydocker | プレフィックス + `D`（Podman 上のコンテナ。要 `DOCKER_HOST`） |
| sqlmux | プレフィックス + `S`（現在のペインの cwd で新規ウィンドウ。`layouts/empty.toml` で起動し、終了時にウィンドウを閉じる） |
| ブラウザで `http://localhost:3000` を開く（WSL） | プレフィックス + `F` |
| ブラウザで `http://localhost:8080` を開く（WSL） | プレフィックス + `B` |
| dev セッション終了 | プレフィックス + `Q`（nvim に `:qa` → セッション kill。下記） |
| 設定再読み込み | プレフィックス + `r` |

コピーモードは vi キー。選択後 `y` で Windows クリップボード（`clip.exe`）へコピーします（WSL 想定）。  
ペイン切り替え時（`pane-focus-in`）に `scripts/zenhan-off.sh` で IME オフ（zenhan 配置時）。

### ステータスバーの Claude 使用量

ステータスバー右側に、Claude Code の 5 時間枠・7 日枠の使用率を表示します（`scripts/claude-usage.sh`、色は 80% で黄、95% で赤）。  
数値は Claude Code の statusLine から `scripts/claude-statusline.sh` が `${XDG_CACHE_HOME:-$HOME/.cache}/claude-usage` に書き出すキャッシュを読んでいます。キャッシュが 6 時間より古い場合は表示しません。

`.claude/settings.json` に設定済みで、`symlink.sh` により `~/.claude/settings.json` にリンクされます。設定内容は次のとおりです。

```json
"statusLine": {
  "type": "command",
  "command": "~/.config/dotfiles/scripts/claude-statusline.sh"
}
```

`claude-statusline.sh` は Claude Code 本体の下部にもモデル名とコンテキスト使用率を表示します。

### dev セッション終了（`Q`）

`scripts/nvim-dev-session-kill.sh` は、Compose ベースの dev tmux セッション向けです。

1. 各 nvim ペインに `:qa` を送信（未保存の変更があれば終了せず、セッションを残します）
2. nvim 終了後、ペイン内に残った子プロセス（LSP など）に SIGTERM
3. compose 環境（`DEV_COMPOSE_ROOT` に `compose.yaml`）がある場合、`frontend` / `backend` コンテナ内の `claude` を停止
4. tmux セッションを kill

前提: グローバル tmux 環境変数 `DEV_COMPOSE_ROOT` に `compose.yaml` があるプロジェクト root、`docker compose`（Podman 互換）が使えること。手動実行: `~/.config/dotfiles/scripts/nvim-dev-session-kill.sh '<session-name>'`.

## 8. Windows Terminal の設定（WSL のみ・任意）

`scripts/symlink.sh` 実行時に、次のパスへ設定ファイルが生成されます。

```
/mnt/c/Users/<Windowsユーザー名>/AppData/Local/Packages/
  Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json
```

WSL ディストリビューション名が `Ubuntu-24.04` 以外の場合は、  
`terminal/settings.json.template` 内のプロファイル名・GUID・`commandline` を環境に合わせて編集してから、  
再度 `source ~/.config/dotfiles/scripts/symlink.sh` を実行してください。

## 9. オプション設定

### SSH 鍵（keychain）

`.bashrc` は対話シェル起動時に `keychain` で SSH 鍵を読み込みます。  
`~/.ssh/id_rsa` または `~/.ssh/id_ed25519` を配置してください。  
Podman コンテナ内（`/run/.containerenv`）では keychain は実行しません。

### SQL LSP（sqls）について（現状: 設定削除済み）

以前は `sqls` + blink.cmp で PostgreSQL 向けの補完を行う設定（`.lazysql.toml` を読む `databaseurl.lua`、`sqls-config.lua`、`after/lsp/sqls.lua`）がありましたが、現在はリポジトリから削除されています。

- `nvim/lua/plugins/mason-lspconfig.lua` の `vim.lsp.enable("sqls")` は残っています（接続設定がないため、有効にしても機能しません）
- 補完を使う場合は、設定の復元（または上記行の削除）が必要です
- sqlmux（tmux プレフィックス + `S`）は `~/.config/sqlmux/connections.toml` で接続を管理しており、Neovim の SQL LSP とは独立しています

### zenhan（日本語 IME 自動オフ）

Neovim / tmux のペイン移動時に IME をオフにする場合、Windows 側に zenhan を配置します（`WIN_USER` は `bash/.bash_user.sh` と同じパス）。

```
C:\Users\<Windowsユーザー名>\bin\zenhan\zenhan.exe
```

`scripts/zenhan-off.sh` は次の場面から呼ばれます。

- Neovim: 挿入・置換モード以外へ切り替えたとき（`nvim/lua/config/zenhan.lua`）
- tmux: ペインにフォーカスが移ったとき（`pane-focus-in` フック）

zenhan が無くても他の設定は問題なく動作します。

### 環境変数（`bash/.bash_env.sh`）

対話シェル以外も含め `.bashrc` より先に読み込まれ、次を設定します。

- `EDITOR` / `VISUAL` / `SQL_EDITOR`（すべて `nvim`）
- `LANG` / `LC_ALL`（`C.utf8`）
- XDG ベースディレクトリ（`XDG_CONFIG_HOME` など）と `LESSHISTFILE`
- `~/.local/bin` を PATH の先頭へ追加
- `GIT_CONFIG_GLOBAL`（`git/config` を指す）
- `BUILDKIT_PROGRESS=plain`

### Bash のエイリアス・関数（`bash/.bash_aliases`）

| 名前 | 内容 |
|------|------|
| `ls` / `ll` / `la` | eza による一覧（アイコン・ディレクトリ優先・git 状態表示） |
| `lt` / `lta [depth]` | eza でツリー表示 |
| `docker` | `podman` のエイリアス |
| `updatesymlink` | `scripts/symlink.sh` を再実行 |
| `dot` | `~/.config/dotfiles` へ移動 |
| `apps [-n] <project>` | `~/apps/<project>` へ移動し、`dev.sh` があれば実行（`-n` は移動のみ）。引数なしで `~/apps` へ移動 |

### lazygit のコミットメッセージ生成（`Ctrl-g`）

lazygit で `Ctrl-g` を押すと、ステージ済みの差分（`git diff --cached`）から Claude にコミットメッセージの候補を生成させ、選んだメッセージでコミットする流れです（`lazygit/config.yml` の `customCommands` → `lazygit/generate-commit-msg.sh`）。

- 候補は英語・日本語それぞれ「簡潔」「詳細（本文付き）」の 4 種類
- 生成は `claude -p --model claude-haiku-5-5` で行うため、`claude` のログインと `gum` / `jq` が必要
- ステージ済みの変更がない場合は終了します

### クリップボード（WSL / tmux）

| 場所 | 挙動 |
|------|------|
| tmux コピーモード（`y`） | `clip.exe` へパイプ（WSL 想定） |
| Neovim（tmux 内） | OSC52 + `unnamedplus`（tmux の `allow-passthrough`） |
| Neovim（tmux 外・WSL） | `+` / `*` を `clip.exe` と PowerShell `Get-Clipboard` に接続 |

WSL の Windows 連携が有効である必要があります。

## 動作確認チェックリスト

- [ ] `echo $GIT_CONFIG_GLOBAL` が `~/.config/dotfiles/git/config` を指している
- [ ] `ls -l ~/.config/nvim` が dotfiles へのシンボリックリンクになっている
- [ ] `ls -l ~/.claude/CLAUDE.md` が dotfiles の `.claude/CLAUDE.md` を指している
- [ ] `git config user.name` / `git config user.email` が期待どおり
- [ ] `nvim --version` が 0.11 以上で、`nvim` がエラーなく起動し、プラグインが読み込まれる
- [ ] `curl --version` が表示され、`.http` ファイルで `<leader>rr` がリクエストを実行できる
- [ ] `.http` を開いたときにハイライトがあり、`:Rest run` / `<leader>rr` で結果ペインが開く
- [ ] （コンテナ内）`:Mason` で `lua_ls` / `stylua` などが Installed になっている
- [ ] （コンテナ内・Vite+ プロジェクト）`:ConformInfo` で `oxfmt` が available、保存時に oxlint 診断が付く
- [ ] （コンテナ内）TS / C# ファイルで `:LspInfo` に vtsls / easy-dotnet LSP が表示される
- [ ] （コンテナ内・.NET SDK あり）`:ConformInfo` で `csharpier` が available
- [ ] `tmux -V` が 3.1 以上で、`tmux` が起動し、プレフィックス + `r` で設定が再読み込みできる
- [ ] `lazygit` が tmux プレフィックス + `G` またはコマンドラインから起動できる
- [ ] lazygit で `Ctrl-g` を押すと、ステージ済みの差分があるときにコミットメッセージ候補が表示される（`gum` / `jq` / `claude` が利用可能）
- [ ] `systemctl --user is-active podman.socket` が `active`
- [ ] 対話シェルで `echo "$DOCKER_HOST"` が `unix://…/podman/podman.sock` を指す
- [ ] `podman run --rm docker.io/library/hello-world` が成功する
- [ ] `podman compose version` が v2 系（例: v2.40.3）を表示し、外部プロバイダ警告が出ない（`containers.conf` の `compose_warning_logs = false`）
- [ ] `lazydocker` または tmux プレフィックス + `D` でコンテナ一覧が開く
- [ ] Podman コンテナ内でプロンプト先頭に `[container]` が表示される（ホストでは `[WSL]` など）
- [ ] `.md` を開いて `<leader>ms` を押すと、ブラウザにプレビューが開く
- [ ] tmux のステータスバー右側に Claude の 5h / 7d 使用量が表示される（Claude Code の statusLine 設定後、`~/.cache/claude-usage` が作成されていること）

## 更新方法

```bash
cd ~/.config/dotfiles
git pull
source ~/.config/dotfiles/scripts/symlink.sh
```

Neovim プラグインの更新:

```bash
nvim
# コマンドモードで
:Lazy sync
```

## ディレクトリ構成

```
dotfiles/
├── .claude/           # Claude Code 設定（CLAUDE.md, settings.json, keybindings.json, hooks/）
├── bash/              # Bash 設定（.bash_env.sh, .bash_user.sh, .bash_aliases など）
├── git/               # Git 共通設定（config.local はローカルのみ）
├── lazygit/           # lazygit 設定（generate-commit-msg.sh 含む）
├── lazydocker/        # lazydocker 設定
├── sqlmux/            # sqlmux 設定（config.toml, keymaps.toml, themes/, layouts/）
├── containers/        # Podman containers.conf（compose 警告抑制など）
├── nvim/              # Neovim 設定（lazy.nvim）
│   ├── after/lsp/     # LSP サーバー別設定（vtsls.lua, lua_ls.lua など）
│   └── lua/
│       ├── config/    # キーマップ、clipboard / zenhan / viteplus-oxc / focus-dim など
│       └── plugins/   # プラグイン spec（easy-dotnet, rest-nvim, mdkite など）
├── scripts/           # symlink.sh, zenhan-off.sh, lazygit-launch.sh, sqlmux-launch.sh, tmux-split.sh,
│                      # nvim-dev-session-kill.sh, claude-statusline.sh, claude-usage.sh
├── terminal/          # Windows Terminal テンプレート
└── tmux/
    ├── colors.conf    # カラーパレット（tmux.conf から source）
    └── tmux.conf      # メイン設定（TPM なし）
```
