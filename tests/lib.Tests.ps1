# Pester 5 이상. 실행: Invoke-Pester -Path .\tests
# lib.ps1은 dot-source하면 콘솔 인코딩·환경 변수를 바꾸고 폴더를 만든다.
# 테스트는 그 부수 효과 없이 함수 정의만 AST로 꺼내 불러온다.

BeforeAll {
    $script:LibPath = Join-Path $PSScriptRoot '..\automation\lib.ps1'
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:LibPath, [ref]$null, [ref]$null)
    $funcs = $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)
    foreach ($f in $funcs) { . ([scriptblock]::Create($f.Extent.Text)) }
}

Describe '스크립트 문법 (automation, .claude\hooks, 하위 폴더 포함)' {
    It '<_> 는 구문 오류가 없다' -ForEach @(
        $repo = Resolve-Path (Join-Path $PSScriptRoot '..')
        foreach ($dir in 'automation', '.claude\hooks') {
            $p = Join-Path $repo $dir
            if (Test-Path -LiteralPath $p) {
                Get-ChildItem -LiteralPath $p -Filter *.ps1 -Recurse -File |
                    ForEach-Object { $_.FullName.Substring($repo.Path.Length + 1) }
            }
        }
    ) {
        $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile(
            (Join-Path (Join-Path $PSScriptRoot '..') $_), [ref]$null, [ref]$errors)
        $errors | Should -BeNullOrEmpty
    }
}

Describe 'Get-FrontMatter' {
    It '단순 key: value 를 읽는다' {
        $fm = Get-FrontMatter "---`ntitle: `"제목`"`nslug: my-post`napproved: false`n---`n본문"
        $fm.title | Should -Be '제목'
        $fm.slug | Should -Be 'my-post'
        $fm.approved | Should -Be 'false'
    }
    It 'CRLF 줄바꿈도 읽는다 (Windows에서 저장한 초안)' {
        $fm = Get-FrontMatter "---`r`nslug: crlf-post`r`napproved: true`r`n---`r`n본문"
        $fm.slug | Should -Be 'crlf-post'
        $fm.approved | Should -Be 'true'
    }
    It 'front matter 가 없으면 빈 해시테이블' {
        (Get-FrontMatter '그냥 본문').Count | Should -Be 0
    }
    It '본문 중간의 --- 블록은 front matter 로 보지 않는다' {
        (Get-FrontMatter "본문`n---`nslug: x`n---").Count | Should -Be 0
    }
    It '값 안의 콜론은 그대로 둔다' {
        (Get-FrontMatter "---`ntitle: A: B`n---").title | Should -Be 'A: B'
    }
}

Describe 'Remove-FrontMatter' {
    It 'front matter 를 지우고 본문만 남긴다' {
        Remove-FrontMatter "---`nslug: x`n---`n`n# 제목`n본문" | Should -Be "# 제목`n본문"
    }
    It 'front matter 가 없으면 그대로' {
        Remove-FrontMatter '# 제목' | Should -Be '# 제목'
    }
}

Describe 'Invoke-AiCli gemini 인자 (스플랫 버그 회귀 테스트)' {
    # 12/17 버그: 옵션 배열을 @( ) 없이 만들면 원소 1개가 문자열로 풀려
    # 스플랫이 글자 단위로 넘겼다 (- - s a n d b o x). 가짜 agy로 실제 인자를 확인한다.
    BeforeAll {
        $script:Root = $TestDrive
        $script:Dirs = @{ Logs = $TestDrive }
        $fake = Join-Path $TestDrive 'fake-agy.cmd'
        Set-Content -Path $fake -Value '@echo ARGS:%*' -Encoding Ascii
        function Get-AgyPath { return (Join-Path $TestDrive 'fake-agy.cmd') }
        function Write-Log { param([string]$Message) $null = $Message }
    }
    It '기본은 --sandbox 를 한 덩어리로 넘긴다' {
        $out = Invoke-AiCli -Name gemini -Prompt 'x' -TimeoutMinutes 7
        $out | Should -Be 'ARGS:--sandbox --print-timeout 7m'
    }
    It '-AllowEdits 면 --mode accept-edits' {
        $out = Invoke-AiCli -Name gemini -Prompt 'x' -AllowEdits
        $out | Should -Be 'ARGS:--mode accept-edits --print-timeout 20m'
    }
}

Describe 'config.example.ps1' {
    BeforeAll {
        . (Join-Path $PSScriptRoot '..\automation\config.example.ps1')
        $script:Example = $Config
    }
    It '서비스 3개가 있다' {
        $script:Example.Services.Count | Should -Be 3
    }
    It '경로·주소는 정해 둔 예시 값 그대로다' {
        $script:Example.BlogRepoPath | Should -Be 'C:\path\to\blog'
        $script:Example.BlogBaseUrl | Should -Be 'https://YOUR_GITHUB_ID.github.io'
    }
    It '파일 어디에도 사용자 폴더 경로가 없다 (주석 포함, 드라이브·구분자 무관)' {
        $text = Get-Content -LiteralPath (Join-Path $PSScriptRoot '..\automation\config.example.ps1') -Raw -Encoding UTF8
        $text | Should -Not -Match '(?i)\b[A-Z]:[\\/]+Users[\\/]+'
    }
}
