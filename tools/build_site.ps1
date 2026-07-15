Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)

$projectRoot = Split-Path -Parent $PSScriptRoot
$manifestPath = Join-Path $projectRoot 'book.json'
$sourceRoot = Join-Path $projectRoot 'src'
$outputRoot = Join-Path $projectRoot 'site'
$assetsRoot = Join-Path $projectRoot 'assets'

if (-not (Get-Command pandoc -ErrorAction SilentlyContinue)) {
    throw 'pandoc is required to build this site. Install Pandoc and run this script again.'
}

$manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
$items = @($manifest.items)
if ($items.Count -lt 1) {
    throw 'book.json does not contain any pages.'
}

foreach ($item in $items) {
    $sourcePath = Join-Path $sourceRoot $item.file
    if (-not (Test-Path -LiteralPath $sourcePath)) {
        throw "Missing source page: $($item.file)"
    }
}

if (Test-Path -LiteralPath $outputRoot) {
    $resolvedOutput = [System.IO.Path]::GetFullPath($outputRoot)
    $resolvedProject = [System.IO.Path]::GetFullPath($projectRoot)
    if (-not $resolvedOutput.StartsWith($resolvedProject, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw 'Refusing to remove an output directory outside this project.'
    }
    Remove-Item -LiteralPath $outputRoot -Recurse -Force
}
New-Item -ItemType Directory -Force -Path $outputRoot, (Join-Path $outputRoot 'assets') | Out-Null
Copy-Item -LiteralPath (Join-Path $assetsRoot 'site.css') -Destination (Join-Path $outputRoot 'assets\\site.css')
Copy-Item -LiteralPath (Join-Path $assetsRoot 'site.js') -Destination (Join-Path $outputRoot 'assets\\site.js')

function Encode-Html([string]$value) {
    return [System.Net.WebUtility]::HtmlEncode($value)
}

function Get-Href($item) {
    if ($item.slug -eq 'index') { return 'index.html' }
    return "$($item.slug).html"
}

function New-NavHtml([string]$currentId) {
    $nav = [System.Text.StringBuilder]::new()
    [void]$nav.Append('<a class="brand" href="index.html"><span>脳に合わせて</span><strong>仕事を回す</strong></a>')
    [void]$nav.Append('<a class="rescue-link" href="rescue.html">今、詰まっている → 3分レスキュー</a>')
    [void]$nav.Append('<nav aria-label="本の目次"><p class="nav-label">読む場所を選ぶ</p><ol class="toc">')
    foreach ($navItem in $items) {
        $title = Encode-Html $navItem.shortTitle
        $href = Get-Href $navItem
        if ($navItem.kind -eq 'part') {
            [void]$nav.Append("<li class=`"toc-part`"><a href=`"$href`">$title</a></li>")
            continue
        }
        $current = if ($navItem.id -eq $currentId) { ' aria-current="page"' } else { '' }
        [void]$nav.Append("<li><a href=`"$href`"$current>$title</a></li>")
    }
    [void]$nav.Append('</ol></nav>')
    [void]$nav.Append('<div class="sidebar-foot"><a href="notice.html">公開版について</a><a href="https://github.com/sugarkwork/adhd-work-playbook-ja" target="_blank" rel="noopener noreferrer">原稿と出典</a></div>')
    return $nav.ToString()
}

function New-PagerHtml($item) {
    $readable = @($items | Where-Object { $_.kind -ne 'part' })
    $currentIndex = -1
    for ($i = 0; $i -lt $readable.Count; $i++) {
        if ($readable[$i].id -eq $item.id) { $currentIndex = $i; break }
    }
    if ($currentIndex -lt 0) { return '' }

    $pager = [System.Text.StringBuilder]::new()
    [void]$pager.Append('<nav class="pager" aria-label="前後のページ">')
    if ($currentIndex -gt 0) {
        $previous = $readable[$currentIndex - 1]
        [void]$pager.Append("<a class=`"pager-prev`" href=`"$(Get-Href $previous)`"><span>← 前へ</span><strong>$(Encode-Html $previous.shortTitle)</strong></a>")
    } else {
        [void]$pager.Append('<span></span>')
    }
    if ($currentIndex -lt ($readable.Count - 1)) {
        $next = $readable[$currentIndex + 1]
        [void]$pager.Append("<a class=`"pager-next`" href=`"$(Get-Href $next)`"><span>次へ →</span><strong>$(Encode-Html $next.shortTitle)</strong></a>")
    }
    [void]$pager.Append('</nav>')
    return $pager.ToString()
}

function New-HeroHtml($item) {
    if ($item.id -ne 'intro') { return '' }
    return @'
<section class="hero" aria-label="読み始める場所">
  <p class="eyebrow">順番に読まなくていい実用書</p>
  <h2>いま詰まっているなら、<br>3分だけでいい。</h2>
  <p>全部を直そうとしない。いまの一件を、頭の外へ出すところから始めます。</p>
  <div class="hero-actions">
    <a class="button button-primary" href="rescue.html">3分レスキューを読む</a>
    <a class="button button-secondary" href="reading-map.html">困りごとから選ぶ</a>
  </div>
</section>
'@
}

$temporaryRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("adhd-book-site-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $temporaryRoot | Out-Null
try {
    foreach ($item in $items) {
        $sourcePath = Join-Path $sourceRoot $item.file
        $fragmentPath = Join-Path $temporaryRoot ("$($item.slug).html")
        & pandoc --from=gfm --to=html5 --wrap=none --syntax-highlighting=none --output=$fragmentPath $sourcePath
        if ($LASTEXITCODE -ne 0) {
            throw "Pandoc failed for $($item.file)."
        }
        $fragment = Get-Content -LiteralPath $fragmentPath -Raw
        $pageTitle = Encode-Html "$($item.title) | $($manifest.title)"
        $navHtml = New-NavHtml $item.id
        $pagerHtml = New-PagerHtml $item
        $heroHtml = New-HeroHtml $item
        $sourceHref = "$($manifest.repositoryUrl)/blob/main/src/$($item.file)"
        $html = @"
<!doctype html>
<html lang="ja">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="description" content="$(Encode-Html $manifest.description)">
  <meta name="theme-color" content="#f6f4ee">
  <link rel="canonical" href="$($manifest.siteUrl)$(Get-Href $item)">
  <link rel="stylesheet" href="assets/site.css">
  <title>$pageTitle</title>
</head>
<body>
  <a class="skip-link" href="#main-content">本文へ移動</a>
  <button class="menu-button" type="button" aria-expanded="false" aria-controls="site-sidebar">目次</button>
  <div class="scrim" data-close-nav></div>
  <aside class="sidebar" id="site-sidebar">$navHtml</aside>
  <main id="main-content" class="content">
    $heroHtml
    <article>
      <div class="article-tools"><a href="$sourceHref" target="_blank" rel="noopener noreferrer">このページの原稿を見る</a><a href="notice.html">注意・出典・訂正</a></div>
      $fragment
    </article>
    $pagerHtml
    <footer><p>調査基準日：2026年7月11日。医療・制度に関する重要な判断は、本文の公式資料と専門家に確認してください。</p><p><a href="notice.html">公開版について</a> · <a href="https://creativecommons.org/licenses/by/4.0/deed.ja" target="_blank" rel="noopener noreferrer">CC BY 4.0</a></p></footer>
  </main>
  <script src="assets/site.js" defer></script>
</body>
</html>
"@
        $outputFile = Join-Path $outputRoot (Get-Href $item)
        [System.IO.File]::WriteAllText($outputFile, $html, [System.Text.UTF8Encoding]::new($false))
    }
} finally {
    if (Test-Path -LiteralPath $temporaryRoot) {
        Remove-Item -LiteralPath $temporaryRoot -Recurse -Force
    }
}

$outputPages = @(Get-ChildItem -LiteralPath $outputRoot -File -Filter '*.html')
if ($outputPages.Count -ne $items.Count) {
    throw "Expected $($items.Count) HTML pages, generated $($outputPages.Count)."
}

[pscustomobject]@{
    Output = $outputRoot
    Pages = $outputPages.Count
    SourceFiles = $items.Count
} | Format-List
