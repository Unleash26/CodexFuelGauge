# Codex Fuel Gauge

[English](README.md) | [日本語](README.ja.md)

macOSの右端に常時表示する、週次 Codex クォータ用の小さなクリック透過ゲージです。

Codex Fuel Gauge は、各ディスプレイの最も右端に、画面いっぱいの実験器具風サイトグラスを描画します。Spacesやフルスクリーンアプリ上でも表示され、クリック、ドラッグ、スクロールはすべて背後のアプリへそのまま通過します。

![Codex Fuel Gaugeのプレビュー: ディスプレイ右端に表示される、画面高いっぱいのケミカル風クォータゲージ](Docs/images/codex-fuel-gauge-preview.png)

_このプレビューは本番のゲージビューから描画したクリーンな18%サンプルです。実際のデスクトップ内容、アカウント情報、利用履歴は含まれません。_

## なぜ作ったか

CodexBarは詳細な利用状況を見るのに優れています。Codex Fuel Gaugeはそのアンビエント版です。メニューも操作もなく、正確な現在値つきの週次残量を一目で把握できます。

## 必要なもの

- macOS 14以降
- CLIをインストール済みの[CodexBar](https://github.com/steipete/CodexBar)
- CodexBar内で有効なCodexログイン
- ソースからビルドする場合はXcode 26と[XcodeGen](https://github.com/yonaskolb/XcodeGen)

CodexBar CLIは **CodexBar → Settings → Advanced → Install CLI** からインストールしてください。アプリが読み取るのは次のコマンドが出力するJSONだけです。

```sh
codexbar usage --provider codex --source auto --format json
```

Codex Fuel Gaugeは認証情報、Cookie、利用履歴を保存しません。

## ビルドと起動

```sh
brew install xcodegen
./Scripts/build-app.sh
open "DerivedData/Build/Products/Release/CodexFuelGauge.app"
```

このアプリはエージェント専用です。Dockアイコンは表示せず、オーバーレイはマウスイベントを受け取りません。終了するにはアクティビティモニタ、または次のコマンドを使います。

```sh
pkill -x CodexFuelGauge
```

## ゲージ

オーバーレイはmacOSメニューバーの直下からディスプレイ下端まで広がります。固定の目盛りは100%、80%、60%、40%、20%、0%で、小さな補助目盛りも表示します。蛍光の試薬レベルは下から満たされ、現在の週次残量は`18%`や`24%`のような実数値として独立して表示されます。

試薬、液面、ポインタ、数値表示、ガラス縁の反射は、残量に応じた連続カラーを共有します。100%はシアン、健全域はグリーン、残量が減るとライムからアンバーへ移り、10%で赤、0%で深い赤になります。

値が変わると、液面が短く発光し、マイクロバブルが一度だけ上昇します。その後は明るいアプリの上でも静かに見えるよう少し暗い常時表示へ戻り、次の値更新で再び明るくなります。固定の20%区切りに現在値が近いときは、正確な位置を保つポインタはそのままに、数値ラベルだけが重なりを避けて移動します。

一時的に利用状況を取得できない場合も、古い値を表示し続けず、サイトグラス中央の控えめなマーカーを表示します。

ゲージは1分ごとに更新されます。詳細な使用量とリセット情報はCodexBarで確認できます。接続されたすべてのディスプレイに、それぞれゲージを表示します。

## プライバシー

Codex Fuel GaugeはローカルのCodexBar CLIを起動し、その標準出力を解析します。Codexの認証情報を直接読んだり、サーバーを動かしたり、分析データを送信したりしません。

## ライセンス

MITライセンスです。Codex Fuel Gaugeは非公式のコミュニティプロジェクトであり、OpenAIとは提携していません。CodexBarはPeter Steinbergerによる別のMITライセンスプロジェクトです。
