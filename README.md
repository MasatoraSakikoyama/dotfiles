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
