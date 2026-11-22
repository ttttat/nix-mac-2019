# macOS の Nix 設定

この設定では、Determinate Nix と nix-darwin を使って macOS のパッケージを管理します。現在の構成は Intel Mac（`x86_64-darwin`）向けで、設定名は `mac-2019` です。

## パッケージの追加と適用

[`flake.nix`](./flake.nix) の `environment.systemPackages` にパッケージを追加します。例えば `hello` を追加する場合：

```nix
environment.systemPackages = [
  pkgs.drawio
  pkgs.uv
  pkgs.vscode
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

## VS Code の設定と拡張機能

VS Code の GUI で設定や拡張機能を変更し、プロファイルとしてエクスポートして Git で保管します。設定変更後は自動で更新されないため、再エクスポートが必要です。

拡張機能は VS Code の **Extensions** ビュー（`Cmd+Shift+X`）で名前や用途を検索してインストールできます。[Visual Studio Marketplace](https://marketplace.visualstudio.com/vscode) でも検索できます。

### 保存

1. VS Code の左下の歯車から **Profiles** を開きます。
2. 保存したいプロファイルの `…` メニューから **Export...** を選びます。
3. 設定や拡張機能など、保存したい項目を選択し、ローカルの `.code-profile` ファイルに保存します。
4. ファイルの内容を確認してから Git リポジトリに追加・コミットします。

設定や MCP サーバーの項目などにトークン、パスワード、個人情報が含まれていないか、Git に追加する前に確認してください。

### 別の PC に復元

1. `.code-profile` ファイルを Git リポジトリから取得します。
2. VS Code の **Profiles** を開き、**New Profile** のメニューから **Import Profile...** を選びます。
3. ファイルを選択し、内容を確認してプロファイルを作成します。

拡張機能は復元先でダウンロードされます。同じバージョンや、すべての拡張機能の動作が保証されるわけではありません。OS 固有のパスなども復元先で確認してください。

詳しくは [VS Code のプロファイル公式ドキュメント](https://code.visualstudio.com/docs/configure/profiles)を参照してください。