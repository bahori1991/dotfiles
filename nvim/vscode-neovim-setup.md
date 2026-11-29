# VSCode-neovim 導入手順

VSCode 拡張機能 [vscode-neovim](https://github.com/vscode-neovim/vscode-neovim) と、素の Neovim の両方で同じ設定を使うための手順です。

前提: Neovim 0.10.0 以上（README より）。

## 1. Neovim のバージョン確認

```bash
nvim --version | head -1
```

0.10.0 未満なら先に更新してください。

## 2. 拡張機能のインストール

VSCode の拡張機能ビューで `vscode-neovim` を検索し、インストールします（発行元: asvetliakov）。

## 3. settings.json の設定（任意）

Neovim の実行パスは通常自動検出されます。明示したい場合のみ、VSCode の `settings.json` に以下を追加します。

```jsonc
{
  // Linux 上の nvim をフルパスで指定する例
  "vscode-neovim.neovimExecutablePaths.linux": "/usr/bin/nvim",
  // Windows 版 VSCode から WSL 内の nvim を使う場合は、拡張機能の README で WSL 用の設定（useWSL）を確認する
  // Escape を Linux 上で正しく扱うための推奨設定（README の tip）
  "keyboard.dispatch": "keyCode"
}
```

WSL 用の設定キーは README の該当箇所で正確な名前を確認してください（ここでは未確定）。

## 4. 設定ファイルの分岐（VSCode 内だけ設定を変える）

拡張機能は `vim.g.vscode` を使って Neovim 側を判定できます。

```lua
if vim.g.vscode then
  -- VSCode 拡張機能内で実行されている
else
  -- 素の Neovim で実行されている
end
```

このリポジトリでは `nvim/init.lua` が `require("config")` を呼んでいるため、`config` 側で分岐します。
※ 分岐を入れる対象ファイルは未確定です。実装する場合は指示してください。

## 5. VSCode 内で無効にするプラグイン

VSCode が担当する機能（UI、LSP、補完、treesitter、ステータスラインなど）は VSCode 内では読み込まないようにします。lazy.nvim の場合は各プラグインに `cond` を指定します。

```lua
{
  "some/plugin",
  cond = not vim.g.vscode,
}
```

対象候補:
- `nvim/lua/plugins/vscode-theme.lua`
- `nvim/lua/plugins/lualine.lua`
- `nvim/lua/plugins/noice.lua`
- `nvim/lua/plugins/oil.lua`
- `nvim/lua/plugins/nvim-ts-autotag.lua`
- `nvim/lua/plugins/markdown.lua`
- `nvim/after/ftplugin/*.lua`（VSCode 内では実行しないようガード）

## 6. VSCode のコマンドを Neovim から呼ぶ

Lua API は `vscode` モジュールを使います（旧名 `vscode-neovim` は非推奨）。

```lua
local vscode = require("vscode")

-- 非同期で実行
vscode.action("editor.action.formatDocument")

-- 同期で実行し、結果を受け取る
local result = vscode.call("_ping") -- "pong" が返る
```

- `vscode.action(name, opts)`: 非同期実行。
- `vscode.call(name, opts, timeout)`: 同期実行。`timeout` は ms、省略時 `-1`（無制限）。
- `vscode.notify(msg)`: VSCode の通知を表示。

注意: `vim.g.vscode` が false の素の Neovim では `require("vscode")` を呼ばないでください（モジュールがありません）。`if vim.g.vscode then` の中だけで使います。

また、`mofiqul/vscode.nvim`（テーマ）も `vscode` という module 名を使います。VSCode 内ではテーマを読み込まないようにしてください。

## 7. 非推奨の API

以下は使わないでください（README より）。

- `VSCodeNotify()` / `VSCodeCall()` → `require('vscode').call()`
- `VSCodeNotifyRange()` / `VSCodeCallRange()` → `require('vscode').call(…, {range = …})`

## 8. 動作確認

素の Neovim:

```bash
nvim
```

起動後に `:lua print(vim.g.vscode)` が `nil` になり、LSP・テーマが従来どおり動くことを確認します。

VSCode-neovim:

1. コマンドパレットで `Developer: Reload Window` を実行。
2. Neovim のコマンドラインで `:lua print(vim.g.vscode)` が `1` になることを確認。
3. `:Lazy` を開き、VSCode 内で無効化したプラグインが読み込まれていないことを確認。
4. `:lua require("vscode").action("editor.action.formatDocument")` が VSCode のフォーマットを実行することを確認。

## 9. トラブルシューティング

- 起動直後にエラーが出る、または設定が効かない → 拡張機能の `vscode-neovim.neovimClean` を有効にすると、プラグインを読まない `nvim --clean` 相当で起動するため、切り分けに使えます。
- 拡張機能の設定や Lua API が変わっている可能性があるため、上記の名前は README（https://github.com/vscode-neovim/vscode-neovim ）で再確認してください。

## 未確認事項

- WSL 用の設定キーの正式名称
- `vim.g.vscode` を拡張機能がどう設定するか（README には判定方法のみ記載）
- 本ドキュメントの Lua コードは提案であり、リポジトリのファイルには適用していません
