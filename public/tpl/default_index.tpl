<?php
namespace {$app}\{$module}{layer};

class Index{$suffix}
{
    public function index()
    {
        return <<<'HTML'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>米柚CMS</title>
    <style>
        body {
            box-sizing: border-box;
            min-height: 100vh;
            min-height: 100svh;
            display: grid;
            place-items: center;
            margin: 0;
            padding: 20px;
            background: #f4f6fa;
            color: #172438;
            font-family: system-ui, "Microsoft YaHei", sans-serif;
        }
        main {
            box-sizing: border-box;
            width: min(100%, 500px);
            padding: clamp(28px, 7vw, 52px);
            border: 1px solid #dce4ef;
            border-radius: 14px;
            background: #fff;
            text-align: center;
        }
        h1 {
            margin: 0;
            font-size: clamp(28px, 5vw, 38px);
            font-weight: 650;
            line-height: 1.3;
        }
        p {
            margin: 12px 0 0;
            color: #536176;
            line-height: 1.65;
        }
    </style>
</head>
<body>
    <main>
        <h1>米柚CMS</h1>
        <p>站点入口已就绪。</p>
    </main>
</body>
</html>
HTML;
    }
}
