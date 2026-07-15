# 『脳に合わせて仕事を回す』公開版

成人ADHDの仕事と生活を、外部化、環境設計、治療、職場支援から扱う根拠志向の実用書です。順番に通読する前提ではなく、困りごとから入り、短い実験を一つだけ持ち帰れるように設計しています。

**読む:** <https://sugarkwork.github.io/adhd-work-playbook-ja/>

## 公開しているもの

- `src/` — HTML版の原稿（30ページ＋公開版について）
- `research/source_ledger.md` — 注釈付き出典台帳
- `research/fact_check.md` — 医学・制度・数値の監査記録
- `research/reader_review.md` — ADHD読者の可読性レビュー
- `tools/build_site.ps1` — 静的HTMLの生成スクリプト

制作用のプロンプト、役割別メモ、草稿、内部作業物は公開対象に含めていません。

## 情報の扱い

調査基準日は **2026年7月11日** です。本書は診断・治療・法律相談の代替ではありません。医療・制度に関する重要な判断は、本文の公式資料と専門家に確認してください。訂正提案は [Issues](https://github.com/sugarkwork/adhd-work-playbook-ja/issues) へお願いします。個人の医療情報や危機的状況は書き込まないでください。

## ローカルでHTMLを作る

Pandoc 3以降と PowerShell 7以降を用意し、次を実行します。

```powershell
./tools/build_site.ps1
```

生成物は `site/` に出力されます。GitHubへのpush後は、GitHub Actionsが同じ生成処理を行い、GitHub Pagesへ公開します。

## ライセンス

本文と研究・解説文書は [CC BY 4.0](LICENSE) です。HTML生成用のコード、CSS、JavaScript、ワークフローは [MIT License](LICENSE-CODE) です。
