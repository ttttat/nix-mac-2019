# macOS の Nix 設定

この設定では、Determinate Nix と nix-darwin を使って macOS のパッケージを管理します。現在の構成は Intel Mac（`x86_64-darwin`）向けで、設定名は `mac-2019` です。

## パッケージの追加と適用

[`flake.nix`](./flake.nix) の `environment.systemPackages` にパッケージを追加します。例えば `hello` を追加する場合：

```nix
environment.systemPackages = [
  pkgs.drawio
  pkgs.uv
  pkgs.vscode
  pkgs.mas
  pkgs.gh
  (pkgs.python3.withPackages (ps: [ ps.pip ]))
  pkgs.hello
];
```

保存後、ターミナルで設定を適用します。

```zsh
sudo darwin-rebuild switch --flake "$HOME/.config/nix-darwin#mac-2019"
```

パッケージは `flake.lock` に記録された Nixpkgs のバージョンに基づいてインストールされます。

### パッケージの検索

1. [NixOS Search](https://search.nixos.org/packages) を開き、Nixpkgs の `26.05` を選択します。
2. パッケージ名や用途で検索し、属性名を確認します。例えば `hello` の属性名は `hello` です。
3. `flake.nix` には `pkgs.hello` のように追加します。

検索サイトの結果と `flake.lock` に記録されたリビジョンは一致しない場合があります。また、パッケージによっては Intel Mac に対応していません。現在の設定での属性やバージョンは、このディレクトリで次のように確認できます。

```zsh
cd ~/.config/nix-darwin
nix eval --raw '.#darwinConfigurations.mac-2019.pkgs.hello.version'
```

VS Code の拡張機能は Nix ではなく、以下のプロファイルを使って管理します。

## 更新と Git への保存

### 1. 作業前の確認

```zsh
cd ~/.config/nix-darwin
git status
```

未コミットの変更がある場合は内容を確認し、必要な変更を保存してから進めます。リモートを設定済みで、作業ツリーがクリーンな場合は、更新を始める前に取得します。

```zsh
git pull --ff-only
```

上流ブランチが未設定の場合は、この操作は設定後に行います。

### 2. Nix の入力を更新して適用

```zsh
nix flake update
sudo darwin-rebuild switch --flake "$HOME/.config/nix-darwin#mac-2019"
```

`nix flake update` は `flake.lock` の Nixpkgs、nix-darwin、nix-homebrew などを更新します。Nixpkgs は `flake.nix` に指定された 26.05 系の範囲で更新され、別のリリースには自動で切り替わりません。Intel Mac 向けのサポートは 26.05 が最後という警告にも注意してください。

`flake.lock` が root 所有で更新できない場合は、所有者を自分に戻してから `nix flake update` を再実行します。

```zsh
sudo chown "$(id -un):$(id -gn)" flake.lock
```

適用が失敗した場合はエラーを確認し、成功するまで次のコミット手順に進まないでください。

### 3. 更新内容を Git に保存

```zsh
git status
git diff
git add flake.lock
git diff --cached
git commit -m "Update Nix inputs"
git push
```

`flake.nix` や README、VS Code のプロファイルも意図して変更した場合は、必要なファイルを `git add` で追加します。コミット前に差分を確認し、秘密情報を含めないでください。`git push` はリモートと上流ブランチが設定済みの場合に実行します。

### 4. 別管理のアプリを更新

- **App Store アプリ**：App Store の「アップデート」画面から更新します。`masApps` はインストールするアプリの一覧であり、`flake.lock` でバージョンを固定しません。
- **VS Code 拡張機能**：VS Code の拡張機能画面で更新し、必要に応じて[プロファイルを再エクスポート](#保存)して Git に保存します。
- **Python の仮想環境**：プロジェクトごとに、そのプロジェクトの方法でパッケージを更新します。
- **Homebrew のパッケージ**：Nix 管理のパッケージとは別に Homebrew で更新します。この設定では `darwin-rebuild switch` 時の自動アップグレードは有効にしていません。

## VS Code の設定と拡張機能

VS Code の GUI で設定や拡張機能を変更し、プロファイルとしてエクスポートして Git で保管します。設定変更後は自動で更新されないため、再エクスポートが必要です。

拡張機能は VS Code の **Extensions** ビュー（`Cmd+Shift+X`）で名前や用途を検索してインストールできます。[Visual Studio Marketplace](https://marketplace.visualstudio.com/vscode) でも検索できます。

### 保存

1. VS Code の左下の歯車から **Profiles** を開きます。
2. 保存したいプロファイルの `…` メニューから **Export...** を選びます。
3. 設定や拡張機能など、保存したい項目を選択し、Download フォルダに `.code-profile` ファイルを保存します。例えば `default.code-profile` という名前にします。
4. このリポジトリからコピー用スクリプトを実行し、プロファイルを [`vscode-profiles/`](./vscode-profiles/) にコピーします。

```zsh
cd ~/.config/nix-darwin
./scripts/copy-vscode-profile.sh
```

スクリプトは `default.code-profile` をコピーします。VS Code から Download フォルダへ同じファイル名でエクスポートしてください。同名の保存先ファイルがすでにある場合は上書きされます。別の名前を使う場合は、スクリプト内の `profile_name` を変更します。

内容を確認し、秘密情報が含まれていないことを確認してから Git に保存します。

```zsh
git add vscode-profiles/
git diff --cached
git commit -m "Update VS Code profile"
git push
```

`git push` はリモートと上流ブランチが設定済みの場合に実行します。

設定や MCP サーバーの項目などにトークン、パスワード、個人情報が含まれていないか、Git に追加する前に確認してください。

### 別の PC に復元

1. Git リポジトリを取得し、`vscode-profiles/` 内の `.code-profile` ファイルを確認します。
2. VS Code の **Profiles** を開き、**New Profile** のメニューから **Import Profile...** を選びます。
3. ファイルを選択し、内容を確認してプロファイルを作成します。

拡張機能は復元先でダウンロードされます。同じバージョンや、すべての拡張機能の動作が保証されるわけではありません。OS 固有のパスなども復元先で確認してください。

詳しくは [VS Code のプロファイル公式ドキュメント](https://code.visualstudio.com/docs/configure/profiles)を参照してください。