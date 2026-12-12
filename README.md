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

1. [NixOS Search](https://search.nixos.org/packages) を開きます。検索対象は **Packages** にします。
2. Nixpkgs のバージョンで **26.05** を選び、検索欄にアプリ名や用途（例：`image editor`、`hello`）を入力します。
3. 結果を選択し、詳細にある **Attribute**（Nix 属性名）を確認します。例えば `hello` の場合、`flake.nix` では `pkgs.hello` と指定します。
4. 詳細ページの **Platforms** に `x86_64-darwin` が含まれることを確認します。この設定は Intel Mac 向けです。ライセンスが非フリー（unfree）の場合は、`nixpkgs.config.allowUnfree = true;` が必要です（現在の設定では有効です）。
5. 確認した属性を [`flake.nix`](./flake.nix) の `environment.systemPackages` に追加し、[設定を適用](#パッケージの追加と適用)します。

検索サイトは選択した Nixpkgs リリースの情報を表示しますが、実際に使うリビジョンは `flake.lock` で固定されています。そのため、表示されるバージョンとローカルで使われるバージョンが異なる場合があります。ローカルでの属性やバージョンは、例えば次のように確認できます。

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

#### Copilot を使う場合

このリポジトリを VS Code で開き、Copilot に「Nix を更新して」と依頼します。[Copilot の指示ファイル](./.github/copilot-instructions.md)に従い、次の流れで進みます。

1. Copilot が作業状態を確認し、`nix flake update` で `flake.lock` を更新します。
2. 更新前後の入力リビジョン、確認できるパッケージのバージョン変更、評価・ビルド結果と警告を確認します。パッケージ単位の変更を確認できなかった場合は、その旨が報告されます。
3. システムに適用するか **Yes/No** で確認されます。**Yes** なら `darwin-rebuild switch` を実行し、結果を報告します。**No** なら適用せず、更新済みの `flake.lock` は作業ツリーに残ります。
4. 適用が成功したら、必要に応じて次の手順で Git に保存します。Copilot は別途依頼されない限り、コミットや push を行いません。

指示ファイルは定期実行を設定するものではありません。適用時には Homebrew や App Store アプリの確認・インストール処理も実行されます。入力に変更がなくても、設定の適用は別途実行できます。

#### 手動で行う場合

リポジトリのルートで入力を更新し、差分を確認してから評価・ビルドします。

```zsh
nix flake update
git diff -- flake.lock
nix eval .#darwinConfigurations.mac-2019.system.drvPath
nix build .#darwinConfigurations.mac-2019.system --no-link
```

評価・ビルドに失敗した場合はエラーを確認し、適用しないでください。内容に問題がなければ、システムに適用します。

```zsh
sudo darwin-rebuild switch --flake "$HOME/.config/nix-darwin#mac-2019"
```

`nix flake update` は `flake.lock` の Nixpkgs、nix-darwin、nix-homebrew などを更新します。Nixpkgs は `flake.nix` に指定された 26.05 系の範囲で更新され、別のリリースには自動で切り替わりません。Intel Mac 向けのサポートは 26.05 が最後という警告にも注意してください。

手動で実行する際、`flake.lock` が root 所有で更新できない場合は、所有者を自分に戻してから `nix flake update` を再実行します。Copilot は所有者を自動変更せず、問題を報告します。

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

変更がなければコミットは不要です。[Copilot の指示ファイル](./.github/copilot-instructions.md)も Git で共有する場合は、内容を確認して `git add .github/copilot-instructions.md` で追加してください。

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

## iPhone・Android タブレットから MacBook で開発する

自宅の Intel MacBook（macOS 26、`mac-2019`）を接続先にします。モバイル版 ChatGPT から Codex に指示し、Mac 上のプロジェクトで編集・ビルド・テストを行います。Docker Sandboxes、Codex Cloud、SSH サーバー、Codex CLI のペアリングは不要です。AI の利用にはインターネット接続が必要です。

### MacBook の準備

1. [ChatGPT の macOS アプリ](https://help.openai.com/ja-jp/articles/9275200-downloading-the-chatgpt-macos-app)をインストールまたは更新します。Intel Mac は macOS 14 以降が対象です。
2. Codex が使えるアカウントでログインし、**Settings → Connections → Control this Mac or PC** が表示されることを確認します。機能の提供状況はアカウントやワークスペースによって異なります。
3. Mac 上で対象のローカルプロジェクトを開きます。初回は検証用フォルダ（例 `~/Development/sandbox`）を使い、Full Access は有効にせず、変更内容を確認できる権限設定にします。必要に応じて開発専用の標準ユーザーを用意します。
4. 電源アダプタに接続して蓋を開け、ChatGPT を起動したままにします。**Settings → Connections** に **Keep this Mac awake** があれば有効にします。macOS の **システム設定 → バッテリー → オプション** でも、電源接続中に画面が消えても自動スリープしないよう設定できます。画面ロックは維持します。

### 端末ごとのペアリング

両端末で ChatGPT 公式アプリを最新版に更新し、Mac と同じアカウント・ワークスペースを選択します。QR コードは端末ごとに発行し、画像や認証情報を Git に保存しないでください。

1. **iPhone** — Mac の **Control this Mac or PC → Set up**（設定済みなら **Add**）で接続を許可し、本人確認を完了します。表示された QR コードを iPhone のカメラで読み取り、ChatGPT で接続を完了します。**Codex** または **Remote** から自宅の MacBook を選びます。
2. **Android タブレット** — Mac で **Add** を選び、新しい QR コードをタブレットで読み取ります。ChatGPT で接続を完了し、**Remote** または **Codex** に同じ MacBook が表示されるか確認します。公式案内には Android が含まれますが、タブレットでの利用可否は実機で確認してください。

### 外出前の動作確認

1. iPhone の Wi-Fi を切り、モバイル回線から MacBook と対象プロジェクトを選択します。次の指示を送ります。

   > pwd と uname -s を実行して、作業場所と OS を教えてください。ファイルは変更しないでください。

2. 実行結果が想定したプロジェクトのパスと `Darwin` であることを確認します。
3. Android タブレットでも同じ接続先を選び、同様に確認します。テストを依頼するときは、実行コマンドと結果を報告し、削除・コミット・プッシュの前に確認を求めるよう指示します。

### 接続できない場合

- Mac が表示されない場合は、スリープ、ネットワーク、ChatGPT の起動状態、各端末のアカウントとワークスペースを確認します。
- 接続メニューがない場合は、アプリの更新とワークスペースの Remote Control 許可設定を確認します。
- 再登録や端末の紛失時は、Mac の **Settings → Connections** で該当端末の接続を解除します。

参考資料 — [OpenAI のリモート接続手順](https://learn.chatgpt.com/docs/remote-connections) ・ [Apple のスリープ設定](https://support.apple.com/ja-jp/guide/mac-help/mchle41a6ccd/mac)
