# dotfiles

macOS (Apple Silicon) 向けの zsh / Neovim / tmux 初期設定です。

## Setup

```bash
./bootstrap
```

`bootstrap` は Homebrew の導入、必要パッケージのインストールと更新、シンボリックリンクの作成、`lazy-lock.json` に基づく Neovim プラグインの復元まで行います。ログインシェルは Homebrew 版 `zsh` に切り替えます。作成済みの管理リンクは再利用し、管理外のファイルやディレクトリと衝突した場合は上書きせずに停止します。変更せずに実行内容を確認するには `./bootstrap --dry-run` を使います。

Git の設定ファイルがなければテンプレートをコピーします。既存の Git 設定と `~/.gitconfig` は変更しません。コミット用の名前とメールアドレスが未設定なら、`git config --global user.name "Your Name"` と `git config --global user.email "you@example.com"` で設定してください。Copilot チャットを使うには、インストールされた `copilot` CLI で GitHub にサインインしてください。

## Uninstall

```bash
./uninstall
```

`uninstall` はログインシェルが Homebrew 版 `zsh` なら `/bin/zsh` に戻し、管理リンクを外します。その後、`git` / `neovim` / `tmux` / `zsh` / `tree-sitter-cli` / `copilot-cli` を、導入元を問わず Homebrew から削除します。Git 設定と Neovim のデータ・状態・キャッシュは残します。Neovim のデータも消す場合は `--remove-neovim-data`、Homebrew 自体も消す場合は `--remove-homebrew` を指定します。変更せずに確認するには `--dry-run` を使います。

## Layout

設定ディレクトリは既定で `~/.config` です。`XDG_CONFIG_HOME` を設定している場合は、以下の `~/.config` の代わりにその値を使います。

- `~/.zshrc` は薄いエントリポイントで、実体は `~/.config/zsh/.zshrc`
- Neovim は `~/.config/nvim/init.lua`
- tmux は `~/.config/tmux/tmux.conf`
- git は `~/.config/git/config` にテンプレートをコピーして使う

## Shortcuts

### Neovim

Leader キーと LocalLeader キーはどちらも `Space`。

#### 全般

| キー | モード | 動作 |
|---|---|---|
| `Esc` `Esc` | ノーマル | 検索ハイライトを消す |
| `Ctrl-n` | ノーマル | nvim-tree の開閉 |

#### Copilot インライン補完（Neovim 標準 LSP + copilot-language-server）

| キー | モード | 動作 |
|---|---|---|
| `Ctrl-l` | 挿入 | 候補を確定 |
| `Ctrl-g` | 挿入 | 次の候補に切り替え |

- 初回のみ、ファイルを開いた状態で `:LspCopilotSignIn` を実行してログインする

#### OpenCode 連携（opencode.nvim）

隣の tmux ペインで `opencode` を起動しておく。Neovim の作業ディレクトリ（`:pwd`）と、OpenCode を起動したディレクトリを同じにすること。

| キー | モード | 動作 |
|---|---|---|
| `Space` `o` `a` | ノーマル / ビジュアル | 質問する（選択範囲、なければカーソル位置を `@this` として付ける） |
| `Space` `o` `s` | ノーマル / ビジュアル | 用意された依頼（explain / fix / review / test など）から選ぶ |
| `Space` `o` `a` | nvim-tree 内 | カーソルのファイル（`m` でマークしたファイルがあればそれら）を付けて質問する |

編集の承認（OpenCode が許可を求めてきたときの差分画面で）

| キー | 動作 |
|---|---|
| `da` | 編集をすべて承認 |
| `dr` | 編集をすべて却下 |
| `dp` | カーソルのある変更箇所だけ取り込む |

プロンプト内で使える記号

| 記号 | 内容 |
|---|---|
| `@this` | 選択範囲（なければカーソル位置） |
| `@buffer` / `@buffers` | 今のバッファ / 開いているバッファすべて |
| `@diagnostics` | エラー・警告 |
| `@visible` | 画面に見えているテキスト |
| `@quickfix` / `@marks` | quickfix リスト / グローバルマーク |

#### 自動で動く設定

- エージェントなど外部でファイルが変更されたら、自動で読み込み直す（`FocusGained` / `BufEnter` / `CursorHold` で `checktime`）
- JS / TS / HTML / CSS / Vue / JSON はインデント幅 2、Go はタブでインデント

### tmux

プレフィックスキーは初期値の `Ctrl-b`。

| キー | 動作 |
|---|---|
| `Ctrl-b` `\|` | 左右に分割（今のディレクトリを引き継ぐ） |
| `Ctrl-b` `-` | 上下に分割（今のディレクトリを引き継ぐ） |
| `Ctrl-b` `h` / `j` / `k` / `l` | ペインを左 / 下 / 上 / 右に移動 |
| `Ctrl-b` `Ctrl-h` / `Ctrl-l` | 前 / 次のウィンドウへ（続けて押せる） |
| `Ctrl-b` `H` / `J` / `K` / `L` | ペインを左 / 下 / 上 / 右に 5 ずつリサイズ（続けて押せる） |
| `Ctrl-b` `[` | コピーモード（vi キー操作。`Space` で選択開始、`Enter` でコピーして macOS のクリップボードへ） |

設定の反映：`tmux source-file ~/.config/tmux/tmux.conf`（端末機能の変更は `tmux detach` → `tmux attach` で反映）
